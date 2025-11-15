package com.ecommerce.inventoryservice.model;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;

import java.time.LocalDateTime;

@Entity
@Table(name = "inventory")
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Inventory {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, unique = true)
    private Long productId;

    @Column(nullable = false)
    private Integer availableStock = 0;

    @Column(nullable = false)
    private Integer reservedStock = 0;

    @Column(nullable = false)
    private Integer totalStock = 0;

    @Column(length = 100)
    private String warehouseLocation;

    @Column(nullable = false)
    private Boolean active = true;

    @CreationTimestamp
    @Column(nullable = false, updatable = false)
    private LocalDateTime createdAt;

    @UpdateTimestamp
    @Column(nullable = false)
    private LocalDateTime updatedAt;

    /**
     * 在庫を予約する
     */
    public boolean reserve(Integer quantity) {
        if (availableStock >= quantity) {
            availableStock -= quantity;
            reservedStock += quantity;
            return true;
        }
        return false;
    }

    /**
     * 予約をキャンセルして在庫に戻す
     */
    public void releaseReservation(Integer quantity) {
        reservedStock -= quantity;
        availableStock += quantity;
    }

    /**
     * 予約を確定して在庫から削除
     */
    public void confirmReservation(Integer quantity) {
        reservedStock -= quantity;
        totalStock -= quantity;
    }

    /**
     * 在庫を追加
     */
    public void addStock(Integer quantity) {
        availableStock += quantity;
        totalStock += quantity;
    }
}
