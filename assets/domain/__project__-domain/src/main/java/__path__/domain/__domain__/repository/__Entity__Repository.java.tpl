package __package__.domain.__domain__.repository;

import __package__.domain.__domain__.model.entity.__Entity__Entity;

public interface __Entity__Repository extends __Entity__Reader {
    /** 原子创建。编号已存在时保留原数据并返回 false。 */
    boolean insertIfAbsent(__Entity__Entity entity);
}
