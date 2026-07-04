package com.expenseharbor.repository;

import com.expenseharbor.entity.Approval;
import com.expenseharbor.entity.enums.ApprovalStatus;
import com.expenseharbor.entity.enums.ExpenseStatus;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Repository
public interface ApprovalRepository extends JpaRepository<Approval, UUID> {

    List<Approval> findByExpenseIdOrderByApprovalLevelAsc(UUID expenseId);

    Optional<Approval> findByExpenseIdAndStatus(UUID expenseId, ApprovalStatus status);

    @Query("SELECT a FROM Approval a " +
            "JOIN FETCH a.expense e " +
            "JOIN FETCH e.submitter " +
            "WHERE a.approver.id = :approverId " +
            "AND a.status = 'PENDING'" +
            "ORDER BY e.createdAt ASC")
    List<Approval> findPendingForApprover(@Param("approverId") UUID approverId);

    long countByApproverIdAndStatus(UUID approverId, ApprovalStatus approvalStatus);
}
