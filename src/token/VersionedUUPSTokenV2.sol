// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {VersionedUUPSTokenV1} from "./VersionedUUPSTokenV1.sol";
import {AirdropStorage} from "../shared/AirdropStorage.sol";

contract VersionedUUPSTokenV2 is VersionedUUPSTokenV1 {
    function airdrop(address[] calldata recipients, uint256 amount) external onlyOwner {
        AirdropStorage.Layout storage $ = AirdropStorage.layout();
        uint256 length = recipients.length;
        for (uint256 i = 0; i < length; ++i) {
            _mint(recipients[i], amount);
        }
        $.airdropCount += 1;
    }

    function airdropCount() external view returns (uint256) {
        return AirdropStorage.layout().airdropCount;
    }

    function version() external pure returns (string memory) {
        return "V2";
    }
}

