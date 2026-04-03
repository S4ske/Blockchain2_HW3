// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {UpgradeableBeacon} from "@openzeppelin/contracts/proxy/beacon/UpgradeableBeacon.sol";
import {VersioningStorage} from "../shared/VersioningStorage.sol";

contract VersionedUpgradeableBeacon is UpgradeableBeacon {
    event VersionRegistered(uint256 indexed versionIndex, address indexed implementation);
    event Rollback(uint256 indexed versionIndex, address indexed implementation);

    error InvalidVersionIndex(uint256 index);

    constructor(address implementation_, address initialOwner) UpgradeableBeacon(implementation_, initialOwner) {
        VersioningStorage.Layout storage $ = VersioningStorage.layout();
        $.versionHistory.push(implementation_);
        $.currentVersionIndex = 0;
        emit VersionRegistered(0, implementation_);
    }

    function versionHistory(uint256 index) external view returns (address) {
        return VersioningStorage.layout().versionHistory[index];
    }

    function versionHistoryLength() external view returns (uint256) {
        return VersioningStorage.layout().versionHistory.length;
    }

    function currentVersionIndex() external view returns (uint256) {
        return VersioningStorage.layout().currentVersionIndex;
    }

    function upgradeTo(address newImplementation) public override onlyOwner {
        super.upgradeTo(newImplementation);
        VersioningStorage.Layout storage $ = VersioningStorage.layout();
        $.versionHistory.push(newImplementation);
        $.currentVersionIndex = $.versionHistory.length - 1;
        emit VersionRegistered($.currentVersionIndex, newImplementation);
    }

    function rollbackTo(uint256 index) external onlyOwner {
        VersioningStorage.Layout storage $ = VersioningStorage.layout();
        if (index >= $.versionHistory.length) {
            revert InvalidVersionIndex(index);
        }
        address implementation_ = $.versionHistory[index];
        super.upgradeTo(implementation_);
        $.currentVersionIndex = index;
        emit Rollback(index, implementation_);
    }
}

