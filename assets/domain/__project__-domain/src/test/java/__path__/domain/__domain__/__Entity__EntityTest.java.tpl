package __package__.domain.__domain__;

import __package__.domain.__domain__.model.entity.__Entity__Entity;
import com.alibaba.cola.exception.BizException;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;

class __Entity__EntityTest {
    @Test
    void stripsNameAndRejectsBlankValues() {
        assertEquals("Demo", new __Entity__Entity("A1", " Demo ").name());
        BizException error = assertThrows(BizException.class, () -> new __Entity__Entity("A2", " "));
        assertEquals("__code___INVALID_NAME", error.getErrCode());
    }
}
