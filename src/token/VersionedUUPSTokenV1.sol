// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {IERC1822Proxiable} from "@openzeppelin/contracts/interfaces/draft-IERC1822.sol";
import {ERC1967Utils} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Utils.sol";
import {UUPSUpgradeable} from "@openzeppelin/contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";
import {VersionedTokenBase} from "./VersionedTokenBase.sol";
import {VersioningStorage} from "../shared/VersioningStorage.sol";

contract VersionedUUPSTokenV1 is VersionedTokenBase, UUPSUpgradeable {
    event VersionRegistered(uint256 indexed versionIndex, address indexed implementation);
    event Rollback(uint256 indexed versionIndex, address indexed implementation);

    error InvalidVersionIndex(uint256 index);

    function initialize(address initialOwner, uint256 initialSupply) external initializer {
        __VersionedTokenBase_init("Onchain Git Token", "OGT", initialOwner, initialSupply);
        __UUPSUpgradeable_init();
        VersioningStorage.Layout storage $ = VersioningStorage.layout();
        $.versionHistory.push(ERC1967Utils.getImplementation());
        $.currentVersionIndex = 0;
        emit VersionRegistered(0, $.versionHistory[0]);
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

    function rollbackTo(uint256 index, bytes calldata data) external payable onlyProxy onlyOwner {
        VersioningStorage.Layout storage $ = VersioningStorage.layout();
        if (index >= $.versionHistory.length) {
            revert InvalidVersionIndex(index);
        }
        address implementation = $.versionHistory[index];
        _upgradeToImplementation(implementation, data);
        $.currentVersionIndex = index;
        emit Rollback(index, implementation);
    }

    function upgradeToAndCall(address newImplementation, bytes memory data) public payable virtual override onlyProxy {
        _authorizeUpgrade(newImplementation);
        _upgradeToImplementation(newImplementation, data);
        VersioningStorage.Layout storage $ = VersioningStorage.layout();
        $.versionHistory.push(newImplementation);
        $.currentVersionIndex = $.versionHistory.length - 1;
        emit VersionRegistered($.currentVersionIndex, newImplementation);
    }

    function _authorizeUpgrade(address newImplementation) internal view override onlyOwner {
        if (newImplementation == address(0)) {
            revert ERC1967Utils.ERC1967InvalidImplementation(address(0));
        }
    }

    function _upgradeToImplementation(address newImplementation, bytes memory data) internal {
        try IERC1822Proxiable(newImplementation).proxiableUUID() returns (bytes32 slot) {
            if (slot != ERC1967Utils.IMPLEMENTATION_SLOT) {
                revert UUPSUnsupportedProxiableUUID(slot);
            }
            ERC1967Utils.upgradeToAndCall(newImplementation, data);
        } catch {
            revert ERC1967Utils.ERC1967InvalidImplementation(newImplementation);
        }
    }
}
