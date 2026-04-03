// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {BeaconProxy} from "@openzeppelin/contracts/proxy/beacon/BeaconProxy.sol";
import {VersionedUpgradeableBeacon} from "../src/beacon/VersionedUpgradeableBeacon.sol";
import {BeaconTokenV1} from "../src/beacon/BeaconTokenV1.sol";
import {BeaconTokenV2} from "../src/beacon/BeaconTokenV2.sol";

contract VersionedBeaconTest is Test {
    address internal owner = makeAddr("owner");
    address internal user = makeAddr("user");

    BeaconTokenV1 internal implementationV1;
    BeaconTokenV2 internal implementationV2;
    VersionedUpgradeableBeacon internal beacon;
    BeaconTokenV1 internal token;

    function setUp() public {
        implementationV1 = new BeaconTokenV1();
        implementationV2 = new BeaconTokenV2();
        beacon = new VersionedUpgradeableBeacon(address(implementationV1), owner);

        BeaconProxy proxy = new BeaconProxy(
            address(beacon),
            abi.encodeCall(BeaconTokenV1.initialize, (owner, 500 ether))
        );

        token = BeaconTokenV1(address(proxy));
    }

    function testBeaconTracksVersionHistory() public view {
        assertEq(beacon.versionHistoryLength(), 1);
        assertEq(beacon.currentVersionIndex(), 0);
        assertEq(beacon.versionHistory(0), address(implementationV1));
        assertEq(token.totalSupply(), 500 ether);
    }

    function testBeaconUpgradeAndRollback() public {
        vm.prank(owner);
        beacon.upgradeTo(address(implementationV2));

        BeaconTokenV2 upgraded = BeaconTokenV2(address(token));
        address[] memory recipients = new address[](1);
        recipients[0] = user;

        vm.prank(owner);
        upgraded.airdrop(recipients, 7 ether);

        assertEq(beacon.versionHistoryLength(), 2);
        assertEq(beacon.currentVersionIndex(), 1);
        assertEq(beacon.versionHistory(1), address(implementationV2));
        assertEq(upgraded.version(), "V2");
        assertEq(token.balanceOf(user), 7 ether);

        vm.prank(owner);
        beacon.rollbackTo(0);

        assertEq(beacon.currentVersionIndex(), 0);

        vm.expectRevert();
        BeaconTokenV2(address(token)).version();
    }

    function testOnlyOwnerCanManageBeaconVersions() public {
        vm.prank(user);
        vm.expectRevert();
        beacon.upgradeTo(address(implementationV2));

        vm.prank(user);
        vm.expectRevert();
        beacon.rollbackTo(0);
    }

    function testInvalidBeaconRollbackIndexReverts() public {
        vm.prank(owner);
        vm.expectRevert(abi.encodeWithSelector(VersionedUpgradeableBeacon.InvalidVersionIndex.selector, 1));
        beacon.rollbackTo(1);
    }
}

