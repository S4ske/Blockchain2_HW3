// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

library AirdropStorage {
    bytes32 internal constant SLOT = 0x38eb546e8c8cf2f72151d05a13c1ed50c61b6071f4a18bbae2461d3fe6a688f5;

    struct Layout {
        uint256 airdropCount;
    }

    function layout() internal pure returns (Layout storage $) {
        assembly {
            $.slot := SLOT
        }
    }
}

