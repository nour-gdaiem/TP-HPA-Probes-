package com.example.demo;

public class FakeDatabase {

    private int counter = 0;
    private boolean blocked = false;
    private final long startTime;

    public FakeDatabase() {
        this.startTime = System.currentTimeMillis();
    }

    public String query() {
        if (blocked) {
            while (true) {
                // blocage complet
            }
        }

        counter++;

        if (counter % 5 == 0) {
            try {
                Thread.sleep(15000); // lenteur plus courte pour la démo
            } catch (InterruptedException e) {
                Thread.currentThread().interrupt();
            }
        }

        if (counter > 10) {
            blocked = true; // blocage plus rapide
        }

        return "data ok - call number " + counter;
    }

    public boolean isStarted() {
        return System.currentTimeMillis() - startTime > 5000;
    }

    public boolean isReady() {
        return isStarted() && !blocked;
    }

    public boolean isBlocked() {
        return blocked;
    }
}