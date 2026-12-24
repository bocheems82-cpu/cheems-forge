package __package__.app.__domain__;

import __package__.api.__Entity__Service;
import __package__.app.__domain__.executor.command.Create__Entity__CmdExe;
import __package__.app.__domain__.executor.query.Get__Entity__QryExe;
import __package__.domain.__domain__.model.entity.__Entity__Entity;
import __package__.dto.__domain__.__Entity__DTO;
import __package__.dto.__domain__.command.Create__Entity__Cmd;
import __package__.dto.__domain__.query.Get__Entity__Qry;
import com.alibaba.cola.dto.SingleResponse;
import com.alibaba.cola.exception.BizException;
import org.springframework.stereotype.Service;

import java.util.function.Supplier;

@Service
public class __Entity__ServiceImpl implements __Entity__Service {
    private final Create__Entity__CmdExe createExecutor;
    private final Get__Entity__QryExe getExecutor;

    public __Entity__ServiceImpl(Create__Entity__CmdExe createExecutor, Get__Entity__QryExe getExecutor) {
        this.createExecutor = createExecutor;
        this.getExecutor = getExecutor;
    }

    @Override
    public SingleResponse<__Entity__DTO> create(Create__Entity__Cmd command) {
        return respond(() -> createExecutor.execute(command));
    }

    @Override
    public SingleResponse<__Entity__DTO> get(Get__Entity__Qry query) {
        return respond(() -> getExecutor.execute(query));
    }

    private SingleResponse<__Entity__DTO> respond(Supplier<__Entity__Entity> useCase) {
        try {
            __Entity__Entity entity = useCase.get();
            return SingleResponse.of(new __Entity__DTO(entity.id(), entity.name()));
        } catch (BizException error) {
            SingleResponse<__Entity__DTO> failure = new SingleResponse<>();
            failure.setSuccess(false);
            failure.setErrCode(error.getErrCode());
            failure.setErrMessage(error.getMessage());
            return failure;
        }
    }
}
