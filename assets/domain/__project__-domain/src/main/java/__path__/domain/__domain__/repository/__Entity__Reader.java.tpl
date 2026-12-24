package __package__.domain.__domain__.repository;

import __package__.domain.__domain__.model.entity.__Entity__Entity;

import java.util.Optional;

public interface __Entity__Reader {
    Optional<__Entity__Entity> findById(String id);
}
