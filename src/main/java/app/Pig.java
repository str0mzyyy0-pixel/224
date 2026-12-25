package app;

public class Pig {
    private final String world;

    public Pig(String world) {
        this.world = world;
    }

    @Override
    public String toString() {
        return "Pig in " + world;
    }
}
