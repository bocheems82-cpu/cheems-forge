package __package__.web.__domain__;

import __package__.api.__Entity__Service;
import __package__.dto.__domain__.__Entity__DTO;
import __package__.dto.__domain__.command.Create__Entity__Cmd;
import __package__.dto.__domain__.query.Get__Entity__Qry;
import com.alibaba.cola.dto.SingleResponse;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/__route__")
public class __Entity__Controller {
    private final __Entity__Service service;

    public __Entity__Controller(__Entity__Service service) {
        this.service = service;
    }

    @PostMapping
    public ResponseEntity<SingleResponse<__Entity__DTO>> create(@RequestBody Create__Entity__Cmd command) {
        return respond(service.create(command), HttpStatus.CREATED);
    }

    @GetMapping("/{id}")
    public ResponseEntity<SingleResponse<__Entity__DTO>> get(@PathVariable String id) {
        return respond(service.get(new Get__Entity__Qry(id)), HttpStatus.OK);
    }

    private ResponseEntity<SingleResponse<__Entity__DTO>> respond(
            SingleResponse<__Entity__DTO> result, HttpStatus successStatus) {
        if (result.isSuccess()) {
            return ResponseEntity.status(successStatus).body(result);
        }
        HttpStatus status = switch (result.getErrCode()) {
            case "__code___INVALID_ID", "__code___INVALID_NAME" -> HttpStatus.BAD_REQUEST;
            case "__code___ALREADY_EXISTS" -> HttpStatus.CONFLICT;
            case "__code___NOT_FOUND" -> HttpStatus.NOT_FOUND;
            default -> HttpStatus.INTERNAL_SERVER_ERROR;
        };
        return ResponseEntity.status(status).body(result);
    }
}
