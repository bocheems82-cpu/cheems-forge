package __package__;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
class __Entity__ApiTest {
    private static final String PATH = "/api/__route__";

    @Autowired
    private MockMvc mvc;

    @Test
    void duplicateCreatePreservesTheOriginal() throws Exception {
        mvc.perform(post(PATH).contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {"id":"A1","name":"First"}
                                """))
                .andExpect(status().isCreated());
        mvc.perform(post(PATH).contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {"id":"A1","name":"Second"}
                                """))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.errCode").value("__code___ALREADY_EXISTS"));
        mvc.perform(get(PATH + "/A1"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.name").value("First"));
    }

    @Test
    void invalidInputDoesNotWrite() throws Exception {
        mvc.perform(post(PATH).contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {"id":"A2","name":" "}
                                """))
                .andExpect(status().isBadRequest());
        mvc.perform(get(PATH + "/A2"))
                .andExpect(status().isNotFound());
    }
}
