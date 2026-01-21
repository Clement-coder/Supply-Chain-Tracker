// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import {Script, console} from "forge-std/Script.sol";
import {SupplyChainTracker} from "../src/SupplyChainTracker.sol";

contract DeploySupplyChainTracker is Script {
    function run() external returns (SupplyChainTracker) {
        vm.startBroadcast();
        
        SupplyChainTracker tracker = new SupplyChainTracker();
        console.log("SupplyChainTracker deployed to:", address(tracker));
        
        vm.stopBroadcast();
        return tracker;
    }
}
