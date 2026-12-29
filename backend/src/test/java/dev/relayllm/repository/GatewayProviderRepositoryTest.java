package dev.relayllm.repository;

import dev.relayllm.domain.GatewayProvider;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import static org.assertj.core.api.Assertions.assertThat;

@SpringBootTest
@Testcontainers(disabledWithoutDocker = true)
class GatewayProviderRepositoryTest {
    @Container
    static final PostgreSQLContainer<?> postgres = new PostgreSQLContainer<>("postgres:16");

    @DynamicPropertySource
    static void databaseProperties(DynamicPropertyRegistry registry) {
        registry.add("spring.datasource.url", postgres::getJdbcUrl);
        registry.add("spring.datasource.username", postgres::getUsername);
        registry.add("spring.datasource.password", postgres::getPassword);
    }

    @Autowired
    GatewayProviderRepository repository;

    @Test
    void persistsProviderThroughFlywaySchema() {
        GatewayProvider saved = repository.saveAndFlush(new GatewayProvider("test-provider", true));
        assertThat(saved.getId()).isNotNull();
        assertThat(repository.findByName("test-provider")).isPresent()
            .get().extracting(GatewayProvider::isEnabled).isEqualTo(true);
    }
}

