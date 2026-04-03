// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";
import {VersionedUUPSTokenV1} from "../src/token/VersionedUUPSTokenV1.sol";
import {VersionedUUPSTokenV2} from "../src/token/VersionedUUPSTokenV2.sol";

contract VersionedUUPSTokenTest is Test {
    address internal owner = makeAddr("owner");
    address internal user = makeAddr("user");

    VersionedUUPSTokenV1 internal implementationV1;
    VersionedUUPSTokenV2 internal implementationV2;
    VersionedUUPSTokenV1 internal token;

    function setUp() public {
        implementationV1 = new VersionedUUPSTokenV1();
        implementationV2 = new VersionedUUPSTokenV2();

        ERC1967Proxy proxy = new ERC1967Proxy(
            address(implementationV1),
            abi.encodeCall(VersionedUUPSTokenV1.initialize, (owner, 1_000 ether))
        );

        token = VersionedUUPSTokenV1(address(proxy));
    }

    function testInitialVersionRegistration() public view {
        assertEq(token.owner(), owner);
        assertEq(token.totalSupply(), 1_000 ether);
        assertEq(token.versionHistoryLength(), 1);
        assertEq(token.currentVersionIndex(), 0);
        assertEq(token.versionHistory(0), address(implementationV1));
    }

    function testUpgradeStoresNewImplementationAndIndex() public {
        vm.prank(owner);
        token.upgradeToAndCall(address(implementationV2), bytes(""));

        VersionedUUPSTokenV2 upgraded = VersionedUUPSTokenV2(address(token));

        assertEq(token.versionHistoryLength(), 2);
        assertEq(token.currentVersionIndex(), 1);
        assertEq(token.versionHistory(1), address(implementationV2));
        assertEq(upgraded.version(), "V2");
    }

    function testRollbackSwitchesToSelectedVersion() public {
        vm.startPrank(owner);
        token.upgradeToAndCall(address(implementationV2), bytes(""));

        VersionedUUPSTokenV2 upgraded = VersionedUUPSTokenV2(address(token));
        address[] memory recipients = new address[](2);
        recipients[0] = user;
        recipients[1] = makeAddr("user2");
        upgraded.airdrop(recipients, 5 ether);

        upgraded.rollbackTo(0, bytes(""));
        vm.stopPrank();

        assertEq(token.currentVersionIndex(), 0);
        assertEq(token.versionHistoryLength(), 2);
        assertEq(token.balanceOf(user), 5 ether);

        vm.expectRevert();
        VersionedUUPSTokenV2(address(token)).version();
    }

    function testOnlyOwnerCanUpgradeOrRollback() public {
        vm.prank(user);
        vm.expectRevert();
        token.upgradeToAndCall(address(implementationV2), bytes(""));

        vm.startPrank(owner);
        token.upgradeToAndCall(address(implementationV2), bytes(""));
        vm.stopPrank();

        vm.prank(user);
        vm.expectRevert();
        VersionedUUPSTokenV2(address(token)).rollbackTo(0, bytes(""));
    }

    function testInvalidRollbackIndexReverts() public {
        vm.prank(owner);
        vm.expectRevert(abi.encodeWithSelector(VersionedUUPSTokenV1.InvalidVersionIndex.selector, 1));
        token.rollbackTo(1, bytes(""));
    }
}

