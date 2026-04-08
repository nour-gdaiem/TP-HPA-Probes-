package com.example.demo;

import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class ProbeController {

    private final FakeDatabase db = new FakeDatabase();

    @GetMapping("/data")
    public String getData() {
        return db.query();
    }

    @GetMapping("/health")
    public ResponseEntity<String> health() {
        if (db.isBlocked()) {
            return ResponseEntity.status(500).body("BLOCKED");
        }
        return ResponseEntity.ok("OK");
    }

    @GetMapping("/ready")
    public ResponseEntity<String> ready() {
        if (db.isReady()) {
            return ResponseEntity.ok("READY");
        }
        return ResponseEntity.status(503).body("NOT READY");
    }
}