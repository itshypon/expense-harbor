package com.expenseharbor.repository;

import com.expenseharbor.entity.Expense;
import com.expenseharbor.entity.enums.ExpenseStatus;
import org.springframework.cglib.core.Local;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.*;
import org.springframework.data.repository.query.Param;
import org.springframework.security.core.parameters.P;
import org.springframework.stereotype.Repository;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;
import java.util.UUID;

@Repository
public interface ExpenseRepository extends JpaRepository<Expense, UUID> {

    Page<Expense> findBySubmitterId(UUID submitterId, Pageable pageable);

    Page<Expense> findByTeamId(UUID teamId, Pageable pageable);

    Page<Expense> findByExpenseStatus(ExpenseStatus status, Pageable pageable);

    Page<Expense> findByTeamIdAndExpenseStatus(UUID teamId, ExpenseStatus status, Pageable pageable);

    List<Expense> findByExpenseStatusIn(List<ExpenseStatus> statuses);

    List<Expense> findByExpenseDateBetween(LocalDate start, LocalDate end);

    @Query("SELECT e FROM Expense e " +
            "WHERE e.submitter.team.id = :teamId " +
            "AND e.expenseStatus = :status " +
            "ORDER BY e.createdAt DESC")
    List<Expense> findTeamExpensesByExpenseStatus(@Param("teamId") UUID teamId,
                                           @Param("status") ExpenseStatus status);

    @Query("SELECT COALESCE(SUM(e.amount), 0) FROM Expense e " +
            "WHERE e.team.id = :teamId " +
            "AND e.expenseStatus IN :statuses " +
            "AND e.expenseDate BETWEEN :startDate AND :endDate")
    BigDecimal calculateTeamSpend(@Param("teamId") UUID teamId,
                                  @Param("statuses") List<ExpenseStatus> statuses,
                                  @Param("startDate") LocalDate startDate,
                                  @Param("endDate") LocalDate endDate);

    @Query("SELECT COUNT(e) FROM Expense e " +
            "WHERE e.team.id = :teamId " +
            "AND e.expenseStatus = :status")
    long countByTeamAndStatus(@Param("teamId") UUID teamId,
                              @Param("status") ExpenseStatus status);

    // Pagination
    @Query("SELECT e FROM Expense e " +
            "JOIN e.submitter s " +
            "WHERE s.team.id = :teamId " +
            "AND e.amount >= :minAmount")
    Page<Expense> findHighValueExpenses(@Param("teamId") UUID teamId,
                                        @Param("minAmount") BigDecimal minAmount,
                                        Pageable pageable);

    // native sql
    @Query(value = """
            SELECT e.* FROM expenses e
            JOIN users u ON e.submitter_id = u.id
            WHERE u.team_id = :teamId
                AND e.status = ANY(CAST(:statuses AS text[]))
            ORDER BY e.amount DESC
            LIMIT :limit
            """,
            nativeQuery = true)
    List<Expense> findTopExpensesByTeamNative(@Param("teamId") UUID teamId,
                                              @Param("statuses") String[] statuses,
                                              @Param("limit") int limit);

    // return raw object
    @Query(value = """
        SELECT TO_CHAR(e.expense_date, 'YYYY-MM') as month,
                SUM(e.amount) AS total_amount,
                COUNT(*) AS expense_count
        FROM expenses e 
        WHERE e.team_id = :teamId
        AND e.expense_date BETWEEN :startDate AND :endDate
        GROUP BY TO_CHAR(e.expense_date, 'YYYY-MM')
        ORDER BY month
        """,
        nativeQuery = true)
    List<Object[]> getMonthlyExpenseSummary(@Param("teamId") UUID teamId,
                                            @Param("startDate") LocalDate startDate,
                                            @Param("endDate") LocalDate endDate);

    // clear automatically to avoid JPA caching bugs - phantom read.. this will evict stale entities so we get fresh data on next findById()
    @Modifying(clearAutomatically = true)
    @Query("UPDATE Expense e SET e.expenseStatus = :newStatus " +
            "WHERE e.id = :expenseId AND e.expenseStatus = :currentStatus")
    int updateStatus(@Param("expenseId") UUID expenseId,
                     @Param("currentStatus") ExpenseStatus currentStatus,
                     @Param("newStatus") ExpenseStatus newStatus);

    // bulk update
    @Modifying(clearAutomatically = true)
    @Query("UPDATE Expense e SET e.expenseStatus = 'REJECTED'," +
            "e.rejectedReason = :reason " +
            "WHERE e.expenseStatus = 'DRAFT' AND e.createdAt < :cutoffDate")
    int bulkRejectStaleDrafts(@Param("cutoffDate") LocalDateTime cutoffDate,
                              @Param("reason") String reason);

    // N+1 problem : Use JOIN FETCH or Entity Graph (better to avoid query pollution)

    @EntityGraph(attributePaths = {"submitter", "category"})
    @Query("SELECT e FROM Expense e WHERE e.team.id = :teamId")
    List<Expense> findByTeamIdWithDetails(@Param("teamId") UUID teamId);

    @EntityGraph(attributePaths = {"submitter", "category"})
    Page<Expense> findByExpenseStatusIn(List<ExpenseStatus> statuses, Pageable pageable);
}
