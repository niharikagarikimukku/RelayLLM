package dev.relayllm.controller;

import org.junit.jupiter.api.Test;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

class StatusControllerTest {
    @Test
    void reportsFoundationStatus() throws Exception {
        MockMvcBuilders.standaloneSetup(new StatusController()).build()
            .perform(get("/api/status"))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.application").value("RelayLLM"))
            .andExpect(jsonPath("$.phase").value("foundation"));
    }
}

