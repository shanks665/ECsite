package com.ecommerce.inventoryservice.controller;

import com.ecommerce.inventoryservice.dto.InventoryRequest;
import com.ecommerce.inventoryservice.dto.InventoryResponse;
import com.ecommerce.inventoryservice.dto.ReservationRequest;
import com.ecommerce.inventoryservice.service.InventoryService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/inventory")
@RequiredArgsConstructor
public class InventoryController {

    private final InventoryService inventoryService;

    @GetMapping("/product/{productId}")
    public ResponseEntity<InventoryResponse> getByProductId(@PathVariable Long productId) {
        InventoryResponse inventory = inventoryService.getByProductId(productId);
        return ResponseEntity.ok(inventory);
    }

    @GetMapping("/check")
    public ResponseEntity<Boolean> checkAvailability(
            @RequestParam Long productId,
            @RequestParam Integer quantity
    ) {
        boolean available = inventoryService.checkAvailability(productId, quantity);
        return ResponseEntity.ok(available);
    }

    @PostMapping
    public ResponseEntity<InventoryResponse> createInventory(@Valid @RequestBody InventoryRequest request) {
        InventoryResponse inventory = inventoryService.createInventory(request);
        return ResponseEntity.status(HttpStatus.CREATED).body(inventory);
    }

    @PutMapping("/product/{productId}/add")
    public ResponseEntity<InventoryResponse> addStock(
            @PathVariable Long productId,
            @RequestParam Integer quantity
    ) {
        InventoryResponse inventory = inventoryService.addStock(productId, quantity);
        return ResponseEntity.ok(inventory);
    }

    @PostMapping("/reserve")
    public ResponseEntity<InventoryResponse> reserveStock(@Valid @RequestBody ReservationRequest request) {
        InventoryResponse inventory = inventoryService.reserveStock(request);
        return ResponseEntity.ok(inventory);
    }

    @PostMapping("/release")
    public ResponseEntity<InventoryResponse> releaseReservation(@Valid @RequestBody ReservationRequest request) {
        InventoryResponse inventory = inventoryService.releaseReservation(
                request.getProductId(), request.getQuantity());
        return ResponseEntity.ok(inventory);
    }

    @PostMapping("/confirm")
    public ResponseEntity<InventoryResponse> confirmReservation(@Valid @RequestBody ReservationRequest request) {
        InventoryResponse inventory = inventoryService.confirmReservation(
                request.getProductId(), request.getQuantity());
        return ResponseEntity.ok(inventory);
    }

    @GetMapping("/low-stock")
    public ResponseEntity<List<InventoryResponse>> getLowStockItems(
            @RequestParam(defaultValue = "10") Integer threshold
    ) {
        List<InventoryResponse> items = inventoryService.getLowStockItems(threshold);
        return ResponseEntity.ok(items);
    }

    @GetMapping("/health")
    public ResponseEntity<String> health() {
        return ResponseEntity.ok("Inventory Service is running");
    }
}
