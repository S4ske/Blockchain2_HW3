// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script} from "forge-std/Script.sol";
import {VersionedUUPSTokenV1} from "../src/token/VersionedUUPSTokenV1.sol";
import {VersionedUUPSTokenV2} from "../src/token/VersionedUUPSTokenV2.sol";

contract UpgradeUUPS is Script {
    function run() external returns (address newImplementation) {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        address proxy = vm.envAddress("PROXY_ADDRESS");

        vm.startBroadcast(deployerPrivateKey);

        VersionedUUPSTokenV2 implementationContract = new VersionedUUPSTokenV2();
        VersionedUUPSTokenV1(proxy).upgradeToAndCall(address(implementationContract), bytes(""));

        vm.stopBroadcast();

        return address(implementationContract);
    }
}

