// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script} from "forge-std/Script.sol";
import {VersionedUpgradeableBeacon} from "../src/beacon/VersionedUpgradeableBeacon.sol";

contract RollbackBeacon is Script {
    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        address beacon = vm.envAddress("BEACON_ADDRESS");
        uint256 versionIndex = vm.envUint("VERSION_INDEX");

        vm.startBroadcast(deployerPrivateKey);
        VersionedUpgradeableBeacon(beacon).rollbackTo(versionIndex);
        vm.stopBroadcast();
    }
}
