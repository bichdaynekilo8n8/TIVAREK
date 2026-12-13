package com.tivarek.week14;

import java.math.BigDecimal;
import java.util.List;
import java.util.Map;
import org.junit.jupiter.api.Test;
import org.springframework.jdbc.core.JdbcTemplate;
import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

class RepairLifecycleTest {
    private final JdbcTemplate db=mock(JdbcTemplate.class);
    private final RepairService repairs=new RepairService(db,null,null,null);

    @Test void intakeCannotReassignExistingCustomersRequest() {
        when(db.queryForList(contains("RepairRequests WITH"),eq(8L)))
            .thenReturn(List.of(Map.of("Status","NEW","CustomerID",3L)));
        when(db.queryForObject(contains("FROM dbo.RepairTickets WHERE RequestID"),eq(Integer.class),eq(8L))).thenReturn(0);
        var problem=assertThrows(RepairProblem.class,()->repairs.intake(8L,4L,null,null,
            "Laptop",null,"Hỏng nguồn","Nguyên vẹn",null,null));
        assertTrue(problem.getMessage().contains("không trùng"));
    }

    @Test void unfinishedPartsMustNotBeChargedOrWarranted() {
        when(db.queryForList(contains("RepairTickets WITH"),eq(9L)))
            .thenReturn(List.of(Map.of("Status","READY")));
        when(db.queryForObject(contains("ValidUntil>SYSUTCDATETIME()"),eq(Integer.class),eq(9L))).thenReturn(0);
        when(db.queryForObject(contains("RepairPartUsages"),eq(Integer.class),eq(9L))).thenReturn(1);
        var problem=assertThrows(RepairProblem.class,()->repairs.handover(9L,BigDecimal.TEN,"CASH","Kiểm thử"));
        assertTrue(problem.getMessage().contains("linh kiện"));
        verify(db,never()).update(startsWith("INSERT INTO dbo.Payments"),any(Object[].class));
    }

    @Test void noExtraLineCanBeAddedToClosedRepair() {
        when(db.queryForList(contains("RepairTickets WITH"),eq(9L)))
            .thenReturn(List.of(Map.of("Status","CANCELLED")));
        var problem=assertThrows(RepairProblem.class,()->repairs.addQuoteLine(9L,8L,"PART",3L,1,BigDecimal.ONE));
        assertTrue(problem.getMessage().contains("đã đóng"));
    }
}
