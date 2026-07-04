package com.expenseharbor.repository;

import com.expenseharbor.entity.User;
import com.expenseharbor.entity.enums.Role;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;
import java.util.UUID;


@Repository
public interface UserRepository extends JpaRepository<User, UUID> {
    Optional<User> findByEmail(String email);

    List<User> findByRole(Role role);

    List<User> findByRoleAndActiveTrue(Role role);

    List<User> findByTeamId(UUID teamId);

    List<User> findByTeamIdAndRole(UUID teamId, Role role);

    boolean existsByEmail(String email);

    long countByTeamIdAndActiveTrue(UUID teamId);

//    void deleteByEmail(String email);
}
