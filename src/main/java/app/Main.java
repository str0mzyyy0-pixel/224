package app;

import java.io.DataInputStream;
import java.io.DataOutputStream;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.util.HashMap;
import java.util.Map;

public class Main {
    private static int counter;

    interface Test {
        String run() throws Exception;
    }

    public static void main(String[] args) {
        check("1. math", () -> {
            long sum = 0;
            for (int i = 1; i <= 1000; i++) {
                sum += (long) i * i;
            }
            return "sum of squares = " + sum + " (expected 333833500)";
        });

        check("2. threads", () -> {
            Object lock = new Object();
            Thread[] threads = new Thread[4];
            for (int t = 0; t < threads.length; t++) {
                threads[t] = new Thread(() -> {
                    for (int i = 0; i < 100; i++) {
                        synchronized (lock) {
                            counter++;
                        }
                        if (i % 25 == 0) {
                            try {
                                Thread.sleep(5);
                            } catch (InterruptedException e) {
                                throw new RuntimeException(e);
                            }
                        }
                    }
                });
                threads[t].start();
            }
            for (Thread thread : threads) {
                thread.join();
            }
            return "counter = " + counter + " (expected 400)";
        });

        // Minecraft creates entities the same way: map -> class -> constructor
        check("3. reflection", () -> {
            Map<String, Class<?>> entities = new HashMap<>();
            entities.put("Pig", Pig.class);
            Object last = null;
            for (int i = 0; i < 20000; i++) {
                last = entities.get("Pig").getConstructor(String.class).newInstance("world " + i);
            }
            return last + " (expected Pig in world 19999)";
        });

        check("4. files", () -> {
            try (DataOutputStream out = new DataOutputStream(new FileOutputStream("level.dat"))) {
                out.writeLong(123456789L);
                out.writeUTF("saved");
            }
            try (DataInputStream in = new DataInputStream(new FileInputStream("level.dat"))) {
                return in.readLong() + " " + in.readUTF() + " (expected 123456789 saved)";
            }
        });

        System.out.println("DONE");
    }

    private static void check(String name, Test test) {
        System.out.println(name + " ...");
        try {
            System.out.println("   " + test.run());
        } catch (Throwable e) {
            System.out.println("   FAILED: " + e);
        }
    }
}
