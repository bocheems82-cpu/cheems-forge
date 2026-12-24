package __package__.api;

import __package__.dto.__domain__.__Entity__DTO;
import __package__.dto.__domain__.command.Create__Entity__Cmd;
import __package__.dto.__domain__.query.Get__Entity__Qry;
import com.alibaba.cola.dto.SingleResponse;

public interface __Entity__Service {
    SingleResponse<__Entity__DTO> create(Create__Entity__Cmd command);
    SingleResponse<__Entity__DTO> get(Get__Entity__Qry query);
}
