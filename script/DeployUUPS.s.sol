// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script} from "forge-std/Script.sol";
import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";
import {VersionedUUPSTokenV1} from "../src/token/VersionedUUPSTokenV1.sol";

contract DeployUUPS is Script {
    function run() external returns (address implementation, address proxy) {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        address initialOwner = vm.envAddress("INITIAL_OWNER");
        uint256 initialSupply = vm.envUint("INITIAL_SUPPLY");

        vm.startBroadcast(deployerPrivateKey);

        VersionedUUPSTokenV1 implementationContract = new VersionedUUPSTokenV1();
        ERC1967Proxy proxyContract = new ERC1967Proxy(
            address(implementationContract),
            abi.encodeCall(VersionedUUPSTokenV1.initialize, (initialOwner, initialSupply))
        );

        vm.stopBroadcast();

        return (address(implementationContract), address(proxyContract));
    }
}

