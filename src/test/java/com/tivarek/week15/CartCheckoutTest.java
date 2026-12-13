package com.tivarek.week15;

import com.tivarek.TivarekApplication;
import java.util.Map;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.mock.web.MockHttpSession;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.servlet.mvc.support.RedirectAttributesModelMap;

import static org.hamcrest.Matchers.*;
import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;
import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.csrf;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest(classes=TivarekApplication.class)
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Transactional
class CartCheckoutTest {
    @Autowired MockMvc mvc;
    @Autowired JdbcTemplate db;

    @Test void unavailableProductCanBeRemovedAndDoesNotBlockAnotherLine() throws Exception {
        var session=new MockHttpSession();
        long id=db.queryForObject("SELECT ProductID FROM dbo.Products WHERE SKU='TEST-MOUSE'",Long.class);
        SaleCart.put(session,"BULK",999999,1);
        mvc.perform(post("/gio-hang/add").session(session).with(csrf()).param("kind","BULK").param("id",""+id))
            .andExpect(flash().attributeExists("success"));
        mvc.perform(get("/gio-hang").session(session)).andExpect(status().isOk())
            .andExpect(content().string(containsString("Mặt hàng ngừng bán")))
            .andExpect(content().string(containsString("TEST-MOUSE")))
            .andExpect(content().string(not(containsString("Tiến hành đặt hàng"))));
        mvc.perform(post("/gio-hang/update").session(session).with(csrf()).param("kind","BULK").param("id","999999").param("quantity","0"))
            .andExpect(flash().attributeExists("success"));
        assertEquals(Map.of("BULK:"+id,1),SaleCart.get(session));
        var checkout=mvc.perform(get("/thanh-toan").session(session))
            .andExpect(status().isOk()).andExpect(content().string(containsString("name=\"cartRevision\""))).andReturn();
        String revision=(String)checkout.getModelAndView().getModel().get("cartRevision");
        mvc.perform(post("/gio-hang/update").session(session).with(csrf()).param("kind","BULK").param("id",""+id).param("quantity","2"))
            .andExpect(flash().attributeExists("success"));
        mvc.perform(post("/thanh-toan").session(session).with(csrf()).param("cartRevision",revision)
            .param("recipientName","Khách thử").param("recipientPhone","0900000000").param("fulfillmentMethod","PICKUP"))
            .andExpect(redirectedUrl("/thanh-toan")).andExpect(flash().attribute("failure",containsString("đã thay đổi")));
        assertEquals(Map.of("BULK:"+id,2),SaleCart.get(session));
    }

    @Test void resubmittingSameCheckoutCannotCreateASecondDraft() {
        var sales=mock(SalesService.class);
        var controller=new SalePageController(sales,null,null);
        var session=new MockHttpSession();
        SaleCart.put(session,"BULK",1,2);
        String revision=SaleCart.revision(session);
        when(sales.create(Map.of("BULK:1",2),"Tên","0900000000",null,"PICKUP",false,null,null))
            .thenReturn(new SalesService.Receipt(1,"SO-1","token"));
        for(int i=0;i<2;i++) {
            var redirect=controller.checkoutPost("Tên","0900000000",null,"PICKUP",revision,session,null,new RedirectAttributesModelMap());
            assertEquals(i==0?"redirect:/don-hang/SO-1?token=token":"redirect:/thanh-toan",redirect);
        }
        verify(sales).create(Map.of("BULK:1",2),"Tên","0900000000",null,"PICKUP",false,null,null);
        verifyNoMoreInteractions(sales);
        assertTrue(SaleCart.get(session).isEmpty());
    }
}
