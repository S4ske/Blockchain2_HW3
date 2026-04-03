// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ERC20Upgradeable} from "@openzeppelin/contracts-upgradeable/token/ERC20/ERC20Upgradeable.sol";
import {OwnableUpgradeable} from "@openzeppelin/contracts-upgradeable/access/OwnableUpgradeable.sol";
import {Initializable} from "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";

abstract contract VersionedTokenBase is Initializable, ERC20Upgradeable, OwnableUpgradeable {
    function __VersionedTokenBase_init(
        string memory name_,
        string memory symbol_,
        address initialOwner,
        uint256 initialSupply
    ) internal onlyInitializing {
        __ERC20_init(name_, symbol_);
        __Ownable_init(initialOwner);
        _mint(initialOwner, initialSupply);
    }

    function mint(address to, uint256 amount) external onlyOwner {
        _mint(to, amount);
    }

    function burn(address from, uint256 amount) external onlyOwner {
        _burn(from, amount);
    }
}

