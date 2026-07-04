package com.expenseharbor.entity;

import com.expenseharbor.entity.enums.ExpenseStatus;
import jakarta.persistence.*;
import lombok.*;
import org.hibernate.annotations.Fetch;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(
        name = "expenses",
        indexes = {
               @Index(name = "idx_expense_submitter", columnList = "submitter_id"),
               @Index(name = "idx_expense_status", columnList = "status"),
               @Index(name = "idx_expense_team", columnList = "team_id"),
               @Index(name = "idx_expense_team_status", columnList = "team_id, status"),
               @Index(name = "idx_expense_date", columnList = "expense_date")
        }
)
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Expense extends BaseEntity{

    @Column(name = "title", nullable = false, length = 150)
    private String title;

    @Column(name = "description", nullable = false, length = 1000)
    private String description;

    @Column(name = "amount", nullable = false, precision = 12, scale = 2)
    private BigDecimal amount;

    @Column(name = "currency", nullable = false)
    @Builder.Default
    private String currency = "INR";

    @Column(name = "expense_date", nullable = false)
    private LocalDate expenseDate;

    @Enumerated(EnumType.STRING)
    @Column(name = "status", nullable = false, length = 30)
    @Builder.Default
    private ExpenseStatus expenseStatus = ExpenseStatus.DRAFT;

    @Column(name = "receipt_url", nullable = false, length = 500)
    private String receipt_url;

    @Column(name = "rejected_reason", length = 500)
    private String rejectedReason;

    @Column(name = "submitted_at")
    private LocalDateTime submittedAt;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "submitter_id", nullable = false)
    private User submitter;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "category_id", nullable = false)
    private Category category;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "team_id", nullable = false)
    private Team team;

    @OneToMany(mappedBy = "expense", cascade = CascadeType.ALL)
    @OrderBy("createdAt ASC")
    @Builder.Default
    private List<Approval> approvals = new ArrayList<>();

    public void addApproval(Approval approval) {
        approvals.add(approval);
        approval.setExpense(this);
    }

    public void removeApproval(Approval approval) {
        approvals.remove(approval);
        approval.setExpense(null);
    }
}
