package com.example.demo;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class CpuController {

    @GetMapping("/load")
    public String generateLoad() {
        long start = System.currentTimeMillis();

        while (System.currentTimeMillis() - start < 20000) {
            double x = Math.sqrt(Math.random());
        }

        return "Load generated!";
    }
}