// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script} from "forge-std/Script.sol";
import {VersionedUUPSTokenV1} from "../src/token/VersionedUUPSTokenV1.sol";

contract RollbackUUPS is Script {
    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        address proxy = vm.envAddress("PROXY_ADDRESS");
        uint256 versionIndex = vm.envUint("VERSION_INDEX");

        vm.startBroadcast(deployerPrivateKey);
        VersionedUUPSTokenV1(proxy).rollbackTo(versionIndex, bytes(""));
        vm.stopBroadcast();
    }
}

