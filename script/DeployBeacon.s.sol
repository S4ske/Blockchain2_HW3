// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script} from "forge-std/Script.sol";
import {BeaconProxy} from "@openzeppelin/contracts/proxy/beacon/BeaconProxy.sol";
import {VersionedUpgradeableBeacon} from "../src/beacon/VersionedUpgradeableBeacon.sol";
import {BeaconTokenV1} from "../src/beacon/BeaconTokenV1.sol";

contract DeployBeacon is Script {
    function run() external returns (address implementation, address beacon, address proxy) {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        address initialOwner = vm.envAddress("INITIAL_OWNER");
        uint256 initialSupply = vm.envUint("INITIAL_SUPPLY");

        vm.startBroadcast(deployerPrivateKey);

        BeaconTokenV1 implementationContract = new BeaconTokenV1();
        VersionedUpgradeableBeacon beaconContract = new VersionedUpgradeableBeacon(
            address(implementationContract),
            initialOwner
        );
        BeaconProxy proxyContract = new BeaconProxy(
            address(beaconContract),
            abi.encodeCall(BeaconTokenV1.initialize, (initialOwner, initialSupply))
        );

        vm.stopBroadcast();

        return (address(implementationContract), address(beaconContract), address(proxyContract));
    }
}

