package __package__.domain.__domain__.model.entity;

import com.alibaba.cola.exception.BizException;

public record __Entity__Entity(String id, String name) {
    public __Entity__Entity {
        if (id == null || !id.matches("[a-zA-Z0-9_-]{1,64}")) {
            throw new BizException("__code___INVALID_ID", "编号限 1 到 64 位字母、数字、短横线或下划线");
        }
        if (name == null || name.isBlank()) {
            throw new BizException("__code___INVALID_NAME", "名称不能为空");
        }
        name = name.strip();
    }
}
