// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import {Test} from "forge-std/Test.sol";
import {SupplyChainTracker} from "../src/SupplyChainTracker.sol";

contract SupplyChainTrackerTest is Test {
    SupplyChainTracker public tracker;
    address public manufacturer = address(0x123);
    address public shipper = address(0x456);
    address public retailer = address(0x789);
    
    function setUp() public {
        tracker = new SupplyChainTracker();
        tracker.authorizeHandler(manufacturer);
        tracker.authorizeHandler(shipper);
        tracker.authorizeHandler(retailer);
    }
    
    function testCreateProduct() public {
        vm.prank(manufacturer);
        tracker.createProduct("iPhone 15");
        
        SupplyChainTracker.Product memory product = tracker.getProduct(1);
        assertEq(product.name, "iPhone 15");
        assertEq(product.manufacturer, manufacturer);
        assertTrue(product.exists);
        
        // Check initial manufacturing stage
        assertEq(tracker.getStageCount(1), 1);
        SupplyChainTracker.Stage memory stage = tracker.getStage(1, 0);
        assertEq(stage.name, "Manufacturing");
        assertEq(stage.handler, manufacturer);
    }
    
    function testAddStage() public {
        vm.prank(manufacturer);
        tracker.createProduct("Laptop");
        
        vm.prank(shipper);
        tracker.addStage(1, "Shipping", "Warehouse A", "Packaged and ready for transport");
        
        assertEq(tracker.getStageCount(1), 2);
        SupplyChainTracker.Stage memory stage = tracker.getStage(1, 1);
        assertEq(stage.name, "Shipping");
        assertEq(stage.location, "Warehouse A");
        assertEq(stage.handler, shipper);
    }
    
    function testFullSupplyChain() public {
        // Create product
        vm.prank(manufacturer);
        tracker.createProduct("Smartphone");
        
        // Add shipping stage
        vm.prank(shipper);
        tracker.addStage(1, "In Transit", "Truck #123", "En route to distribution center");
        
        // Add distribution stage
        vm.prank(shipper);
        tracker.addStage(1, "Distribution", "DC-East", "Arrived at distribution center");
        
        // Add retail stage
        vm.prank(retailer);
        tracker.addStage(1, "Retail", "Store #456", "Available for purchase");
        
        // Verify complete chain
        assertEq(tracker.getStageCount(1), 4);
        
        SupplyChainTracker.Stage[] memory stages = tracker.getAllStages(1);
        assertEq(stages[0].name, "Manufacturing");
        assertEq(stages[1].name, "In Transit");
        assertEq(stages[2].name, "Distribution");
        assertEq(stages[3].name, "Retail");
    }
    
    function testTrackProduct() public {
        vm.prank(manufacturer);
        tracker.createProduct("Tablet");
        
        vm.prank(shipper);
        tracker.addStage(1, "Shipped", "Port", "Exported overseas");
        
        (SupplyChainTracker.Product memory product, SupplyChainTracker.Stage[] memory stages) = tracker.trackProduct(1);
        
        assertEq(product.name, "Tablet");
        assertEq(stages.length, 2);
        assertEq(stages[0].name, "Manufacturing");
        assertEq(stages[1].name, "Shipped");
    }
    
    function testUnauthorizedAccess() public {
        address unauthorized = address(0x999);
        
        vm.prank(unauthorized);
        vm.expectRevert("Not authorized");
        tracker.createProduct("Unauthorized Product");
    }
    
    function testNonExistentProduct() public {
        vm.expectRevert("Product does not exist");
        tracker.getProduct(999);
    }
}
