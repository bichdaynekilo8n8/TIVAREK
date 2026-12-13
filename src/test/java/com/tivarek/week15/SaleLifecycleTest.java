package com.tivarek.week15;

import com.tivarek.week10.Money;
import com.tivarek.week12.InventoryService;
import com.tivarek.week12.StockProblem;
import com.tivarek.week16.WarrantyIssuanceService;
import com.tivarek.week8.AuditService;
import java.math.BigDecimal;
import java.util.List;
import java.util.Map;
import org.junit.jupiter.api.Test;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.security.test.context.support.WithMockUser;
import org.springframework.test.context.junit.jupiter.SpringJUnitConfig;
import org.springframework.context.annotation.Configuration;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@SpringJUnitConfig
class SaleLifecycleTest {
    @Configuration static class TestConfig { }
    private final JdbcTemplate db=mock(JdbcTemplate.class);
    private final WarrantyIssuanceService warranties=mock(WarrantyIssuanceService.class);
    private final SalesService sales=spy(new SalesService(db,null,mock(AuditService.class),warranties));
    private final InventoryService inventory=new InventoryService(db,mock(AuditService.class),sales);
    private final SaleWorkflowService workflow=new SaleWorkflowService(db,sales,inventory,mock(AuditService.class),warranties);

    private SalesService.Detail partialReturn(String status,String paid) {
        var line=Map.<String,Object>of("UnitPrice",new BigDecimal("100.00"),"Quantity",3,
            "DiscountAmount",new BigDecimal("30"),"TaxRate",BigDecimal.TEN,"Shipped",3,"Returned",1);
        return new SalesService.Detail(Map.of("Status",status),List.of(line),List.of(),List.of(),List.of(),
                new BigDecimal("302.00"),new BigDecimal(paid)); // incl. 5.00 shipping
    }

    @Test void fullySettledPartialReturnCompletesWithOriginalDiscountTaxAndShipping() {
        var detail=partialReturn("FULFILLING","203.00");
        assertEquals(new BigDecimal("99.00"),detail.returnedValue());
        assertEquals(0,detail.balance().signum());
        when(db.queryForMap(anyString(),eq(7L))).thenReturn(Map.of("Status","FULFILLING"));
        doReturn(detail).when(sales).detail(7L);
        sales.syncStatus(7L);
        verify(db).update(contains("CompletedAt"),eq("COMPLETED"),eq("COMPLETED"),eq(7L));
        verify(warranties).issueCompletedSale(7L);
    }

    @Test void afterRefundCompletionDateAndWarrantyAreNotRewritten() {
        when(db.queryForMap(anyString(),eq(7L))).thenReturn(Map.of("Status","COMPLETED"));
        sales.syncStatus(7L);
        verify(db,never()).update(contains("CompletedAt"),any(Object[].class));
        verifyNoInteractions(warranties);
    }

    @Test void cannotCollectAgainForReturnedMerchandise() {
        when(db.queryForList(contains("SalesOrders WITH"),eq(7L))).thenReturn(List.of(Map.of("Status","COMPLETED")));
        doReturn(partialReturn("COMPLETED","203.00")).when(sales).detail(7L);
        assertThrows(SaleProblem.class,()->workflow.payment(7L,BigDecimal.ONE,"CASH",null,"cash-collection-01"));
        verify(db,never()).update(any(org.springframework.jdbc.core.PreparedStatementCreator.class),any(org.springframework.jdbc.support.KeyHolder.class));
    }

    @Test void refundByTransferRequiresReference() {
        when(db.queryForList(contains("SalesOrders WITH"),eq(7L))).thenReturn(List.of(Map.of("Status","COMPLETED")));
        var problem=assertThrows(SaleProblem.class,()->workflow.refund(7L,1L,BigDecimal.TEN,"BANK_TRANSFER"," ","return-money-01"));
        assertTrue(problem.getMessage().contains("tham chiếu"));
    }

    @Test @WithMockUser(authorities={"STOCK_ISSUE","SALE_FULFILL"})
    void postingOldStockDraftRechecksOrderStatusBeforeMovingStock() {
        when(db.queryForList(contains("FROM dbo.InventoryDocuments"),eq(12L)))
            .thenReturn(List.of(Map.of("Status","DRAFT","DocumentType","SALE_ISSUE")));
        when(db.queryForList(contains("JOIN dbo.SalesDeliveries"),eq(12L)))
            .thenReturn(List.of(Map.of("OrderID",7L,"Status","CANCELLED")));
        var problem=assertThrows(StockProblem.class,()->inventory.post(12L));
        assertTrue(problem.getMessage().contains("được phép giao"));
        verify(db,never()).update(contains("POSTED"),anyLong());
    }

    @Test void acceptedAmountsFitDecimalNineteenTwo() {
        assertTrue(Money.valid(new BigDecimal("99999999999999999.99")));
        assertFalse(Money.valid(new BigDecimal("100000000000000000")));
        assertFalse(Money.valid(new BigDecimal("1E+17")));
        assertFalse(Money.valid(new BigDecimal("1.001")));
    }
}
