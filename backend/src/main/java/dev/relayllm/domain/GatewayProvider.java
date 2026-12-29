package dev.relayllm.domain;

import jakarta.persistence.*;
import java.time.Instant;
import java.util.UUID;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;

@Entity
@Table(name = "providers")
public class GatewayProvider {
    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;
    @Column(nullable = false, unique = true, length = 80)
    private String name;
    @Column(nullable = false)
    private boolean enabled;
    @CreationTimestamp
    @Column(name = "created_at", nullable = false, updatable = false)
    private Instant createdAt;
    @UpdateTimestamp
    @Column(name = "updated_at", nullable = false)
    private Instant updatedAt;

    protected GatewayProvider() {}
    public GatewayProvider(String name, boolean enabled) {
        this.name = name;
        this.enabled = enabled;
    }
    public UUID getId() { return id; }
    public String getName() { return name; }
    public boolean isEnabled() { return enabled; }
}

