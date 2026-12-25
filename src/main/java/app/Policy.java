package app;

import org.teavm.extension.Autoregistered;
import org.teavm.extension.spi.reflection.SimpleReflectionPolicy;

@Autoregistered
public class Policy extends SimpleReflectionPolicy {
    @Override
    protected void setup() {
        selectClass("app.Pig").reflectableMembers(PUBLIC.or(PUBLIC.negate())).foundByName();
    }
}
