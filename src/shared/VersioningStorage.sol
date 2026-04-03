// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

library VersioningStorage {
    bytes32 internal constant SLOT = 0xb759d3a63deb7e8ff46b4acf31d06a76bccf4c91b1d0994f96633a88a446d57b;

    struct Layout {
        address[] versionHistory;
        uint256 currentVersionIndex;
    }

    function layout() internal pure returns (Layout storage $) {
        assembly {
            $.slot := SLOT
        }
    }
}

