package com.ecommerce.orderservice.dto;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.NotNull;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.List;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class OrderRequest {

    @NotNull(message = "ユーザーIDは必須です")
    private Long userId;

    @NotEmpty(message = "注文アイテムは少なくとも1つ必要です")
    @Valid
    private List<OrderItemRequest> items;

    private String shippingAddress;

    private String notes;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    @Builder
    public static class OrderItemRequest {
        @NotNull(message = "商品IDは必須です")
        private Long productId;

        @NotNull(message = "数量は必須です")
        private Integer quantity;
    }
}
