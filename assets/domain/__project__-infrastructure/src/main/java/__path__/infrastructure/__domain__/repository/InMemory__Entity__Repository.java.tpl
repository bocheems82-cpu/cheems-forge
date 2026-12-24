package __package__.infrastructure.__domain__.repository;

import __package__.domain.__domain__.model.entity.__Entity__Entity;
import __package__.domain.__domain__.repository.__Entity__Repository;
import org.springframework.stereotype.Repository;

import java.util.Optional;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.ConcurrentMap;

@Repository
public class InMemory__Entity__Repository implements __Entity__Repository {
    private final ConcurrentMap<String, __Entity__Entity> entries = new ConcurrentHashMap<>();

    @Override
    public Optional<__Entity__Entity> findById(String id) {
        return Optional.ofNullable(entries.get(id));
    }

    @Override
    public boolean insertIfAbsent(__Entity__Entity entity) {
        return entries.putIfAbsent(entity.id(), entity) == null;
    }
}
