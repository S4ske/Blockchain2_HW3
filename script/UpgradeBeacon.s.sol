// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script} from "forge-std/Script.sol";
import {VersionedUpgradeableBeacon} from "../src/beacon/VersionedUpgradeableBeacon.sol";
import {BeaconTokenV2} from "../src/beacon/BeaconTokenV2.sol";

contract UpgradeBeacon is Script {
    function run() external returns (address newImplementation) {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        address beacon = vm.envAddress("BEACON_ADDRESS");

        vm.startBroadcast(deployerPrivateKey);

        BeaconTokenV2 implementationContract = new BeaconTokenV2();
        VersionedUpgradeableBeacon(beacon).upgradeTo(address(implementationContract));

        vm.stopBroadcast();

        return address(implementationContract);
    }
}

