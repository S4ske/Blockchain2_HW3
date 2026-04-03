// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {VersionedTokenBase} from "../token/VersionedTokenBase.sol";

contract BeaconTokenV1 is VersionedTokenBase {
    function initialize(address initialOwner, uint256 initialSupply) external initializer {
        __VersionedTokenBase_init("Beacon Git Token", "BGT", initialOwner, initialSupply);
    }
}

