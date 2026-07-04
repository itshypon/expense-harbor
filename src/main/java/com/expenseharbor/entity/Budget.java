package com.expenseharbor.entity;

import jakarta.persistence.*;
import lombok.*;

import java.math.BigDecimal;

@Entity
@Table(
        name = "budgets",
        uniqueConstraints = {
                @UniqueConstraint(
                        name = "uk_budget_team_category_period",
                        columnNames = {"team_id", "category_id", "budget_month", "budget_year"}
                )
        }
)
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Budget extends BaseEntity {

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "team_id", nullable = false)
    private Team team;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "category_id", nullable = false)
    private Category category;

    @Column(name = "monthly_limit", nullable = false, precision = 12, scale = 2)
    private BigDecimal monthlyLimit;

    @Column(name = "current_spend", nullable = false, precision = 12, scale = 2)
    @Builder.Default
    private BigDecimal currentSpend = BigDecimal.ZERO;

    @Column(name = "budget_month", nullable = false)
    private Integer budgetMonth;

    @Column(name = "budget_year", nullable = false)
    private Integer budgetYear;

    public BigDecimal getRemainingBudget() {
        return monthlyLimit.subtract(currentSpend);
    }

    public boolean isOverBudget() {
        return currentSpend.compareTo(monthlyLimit) > 0;
    }

}
