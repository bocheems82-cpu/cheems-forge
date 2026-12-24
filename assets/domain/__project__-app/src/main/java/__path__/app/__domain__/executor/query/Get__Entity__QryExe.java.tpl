package __package__.app.__domain__.executor.query;

import __package__.domain.__domain__.model.entity.__Entity__Entity;
import __package__.domain.__domain__.repository.__Entity__Reader;
import __package__.dto.__domain__.query.Get__Entity__Qry;
import com.alibaba.cola.exception.BizException;
import org.springframework.stereotype.Component;

@Component
public class Get__Entity__QryExe {
    private final __Entity__Reader reader;

    public Get__Entity__QryExe(__Entity__Reader reader) {
        this.reader = reader;
    }

    public __Entity__Entity execute(Get__Entity__Qry query) {
        return reader.findById(query.id())
                .orElseThrow(() -> new BizException("__code___NOT_FOUND", "记录不存在"));
    }
}
