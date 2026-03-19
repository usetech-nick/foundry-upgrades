// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Test} from "forge-std/Test.sol";
import {DeployBox} from "../script/DeployBox.s.sol";
import {UpgradeBox} from "../script/UpgradeBox.s.sol";
import {BoxV1} from "../src/BoxV1.sol";
import {BoxV2} from "../src/BoxV2.sol";

contract DeployAndUpgradeTest is Test {
    DeployBox public deployer;
    UpgradeBox public upgrader;
    address public OWNER = makeAddr("owner");

    address public proxy;

    function setUp() public {
        deployer = new DeployBox();
        upgrader = new UpgradeBox();
        proxy = deployer.run(); // right now, points to boxV1
    }

    function testProxyStartsWithBoxV1() public {
        assertEq(BoxV1(proxy).version(), 1);
    }

    function testUpgrades() public {
        BoxV2 boxV2 = new BoxV2();

        // call upgrade directly as owner
        vm.prank(address(deployer));
        BoxV1(proxy).upgradeToAndCall(address(boxV2), "");

        assertEq(2, BoxV2(proxy).version());

        BoxV2(proxy).setValue(7);
        assertEq(7, BoxV2(proxy).getValue());
    }

    function testOnlyOwnerCanUpgrade() public {
        BoxV2 boxV2 = new BoxV2();

        address attacker = makeAddr("attacker");

        vm.prank(attacker);
        vm.expectRevert();
        upgrader.upgradeBox(proxy, address(boxV2));
    }
}
