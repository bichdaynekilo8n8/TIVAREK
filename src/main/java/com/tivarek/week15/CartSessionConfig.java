package com.tivarek.week15;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.util.HttpSessionMutexListener;

@Configuration(proxyBeanMethods=false)
class CartSessionConfig {
    @Bean
    HttpSessionMutexListener cartSessionMutexListener() {
        return new HttpSessionMutexListener();
    }
}
