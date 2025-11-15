package com.ecommerce.inventoryservice.service;

import com.ecommerce.inventoryservice.dto.InventoryRequest;
import com.ecommerce.inventoryservice.dto.InventoryResponse;
import com.ecommerce.inventoryservice.dto.ReservationRequest;
import com.ecommerce.inventoryservice.exception.InsufficientStockException;
import com.ecommerce.inventoryservice.exception.ResourceNotFoundException;
import com.ecommerce.inventoryservice.model.Inventory;
import com.ecommerce.inventoryservice.repository.InventoryRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Slf4j
public class InventoryService {

    private final InventoryRepository inventoryRepository;

    @Transactional(readOnly = true)
    public InventoryResponse getByProductId(Long productId) {
        Inventory inventory = inventoryRepository.findByProductId(productId)
                .orElseThrow(() -> new ResourceNotFoundException("在庫情報が見つかりません: " + productId));
        return mapToResponse(inventory);
    }

    @Transactional(readOnly = true)
    public boolean checkAvailability(Long productId, Integer quantity) {
        return inventoryRepository.findByProductId(productId)
                .map(inv -> inv.getAvailableStock() >= quantity)
                .orElse(false);
    }

    @Transactional
    public InventoryResponse createInventory(InventoryRequest request) {
        if (inventoryRepository.existsByProductId(request.getProductId())) {
            throw new IllegalArgumentException("この商品の在庫は既に存在します");
        }

        Inventory inventory = Inventory.builder()
                .productId(request.getProductId())
                .availableStock(request.getQuantity())
                .reservedStock(0)
                .totalStock(request.getQuantity())
                .warehouseLocation(request.getWarehouseLocation())
                .active(true)
                .build();

        inventory = inventoryRepository.save(inventory);
        log.info("Created inventory for product: {}", request.getProductId());
        return mapToResponse(inventory);
    }

    @Transactional
    public InventoryResponse addStock(Long productId, Integer quantity) {
        Inventory inventory = inventoryRepository.findByProductIdWithLock(productId)
                .orElseThrow(() -> new ResourceNotFoundException("在庫情報が見つかりません: " + productId));

        inventory.addStock(quantity);
        inventory = inventoryRepository.save(inventory);
        log.info("Added {} stock for product: {}", quantity, productId);
        return mapToResponse(inventory);
    }

    @Transactional
    public InventoryResponse reserveStock(ReservationRequest request) {
        Inventory inventory = inventoryRepository.findByProductIdWithLock(request.getProductId())
                .orElseThrow(() -> new ResourceNotFoundException("在庫情報が見つかりません: " + request.getProductId()));

        if (!inventory.reserve(request.getQuantity())) {
            throw new InsufficientStockException(
                    String.format("在庫不足: 商品ID=%d, 必要数=%d, 利用可能数=%d",
                            request.getProductId(), request.getQuantity(), inventory.getAvailableStock())
            );
        }

        inventory = inventoryRepository.save(inventory);
        log.info("Reserved {} stock for product: {}", request.getQuantity(), request.getProductId());
        return mapToResponse(inventory);
    }

    @Transactional
    public InventoryResponse releaseReservation(Long productId, Integer quantity) {
        Inventory inventory = inventoryRepository.findByProductIdWithLock(productId)
                .orElseThrow(() -> new ResourceNotFoundException("在庫情報が見つかりません: " + productId));

        inventory.releaseReservation(quantity);
        inventory = inventoryRepository.save(inventory);
        log.info("Released {} reservation for product: {}", quantity, productId);
        return mapToResponse(inventory);
    }

    @Transactional
    public InventoryResponse confirmReservation(Long productId, Integer quantity) {
        Inventory inventory = inventoryRepository.findByProductIdWithLock(productId)
                .orElseThrow(() -> new ResourceNotFoundException("在庫情報が見つかりません: " + productId));

        inventory.confirmReservation(quantity);
        inventory = inventoryRepository.save(inventory);
        log.info("Confirmed {} reservation for product: {}", quantity, productId);
        return mapToResponse(inventory);
    }

    @Transactional(readOnly = true)
    public List<InventoryResponse> getLowStockItems(Integer threshold) {
        return inventoryRepository.findByAvailableStockLessThan(threshold)
                .stream()
                .map(this::mapToResponse)
                .collect(Collectors.toList());
    }

    private InventoryResponse mapToResponse(Inventory inventory) {
        return InventoryResponse.builder()
                .id(inventory.getId())
                .productId(inventory.getProductId())
                .availableStock(inventory.getAvailableStock())
                .reservedStock(inventory.getReservedStock())
                .totalStock(inventory.getTotalStock())
                .warehouseLocation(inventory.getWarehouseLocation())
                .active(inventory.getActive())
                .createdAt(inventory.getCreatedAt())
                .build();
    }
}
