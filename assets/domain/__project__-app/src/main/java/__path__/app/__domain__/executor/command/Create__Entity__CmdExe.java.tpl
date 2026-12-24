package __package__.app.__domain__.executor.command;

import __package__.domain.__domain__.model.entity.__Entity__Entity;
import __package__.domain.__domain__.repository.__Entity__Repository;
import __package__.dto.__domain__.command.Create__Entity__Cmd;
import com.alibaba.cola.exception.BizException;
import org.springframework.stereotype.Component;

@Component
public class Create__Entity__CmdExe {
    private final __Entity__Repository repository;

    public Create__Entity__CmdExe(__Entity__Repository repository) {
        this.repository = repository;
    }

    public __Entity__Entity execute(Create__Entity__Cmd command) {
        __Entity__Entity entity = new __Entity__Entity(command.id(), command.name());
        if (!repository.insertIfAbsent(entity)) {
            throw new BizException("__code___ALREADY_EXISTS", "编号已存在");
        }
        return entity;
    }
}
