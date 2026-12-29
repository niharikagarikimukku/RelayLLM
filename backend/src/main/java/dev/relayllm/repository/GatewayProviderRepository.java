package dev.relayllm.repository;

import dev.relayllm.domain.GatewayProvider;
import java.util.Optional;
import java.util.UUID;
import org.springframework.data.jpa.repository.JpaRepository;

public interface GatewayProviderRepository extends JpaRepository<GatewayProvider, UUID> {
    Optional<GatewayProvider> findByName(String name);
}

