//SDPX-License-Identifier: MIT
pragma solidity 0.8.24;

import "forge-std/Test.sol";
import "../src/StakingToken.sol";
import "../src/StakingApp.sol";
import "../src/IStakingApp.sol";

contract StakingAppTest is Test {
    StakingToken public stakingToken;
    StakingApp public stakingApp;

    address public owner = vm.addr(1);

    string public name_ = "Staking Token";
    string public symbol_ = "STK";
    uint256 public stakingPeriod = 1 days;
    uint256 public fixedStakingAmount = 10 ether;
    uint256 public rewardPerPeriod = 10; // 10% reward per period

    function setUp() public {
        stakingToken = new StakingToken(name_, symbol_);
        stakingApp = new StakingApp(address(stakingToken), owner, stakingPeriod, 
        fixedStakingAmount, rewardPerPeriod);
    }

    function testStakingTokenLoaded() public view {
        assert(address(stakingToken) != address(0));
    }

    function testStakingAppLoaded() public view {
        assert(address(stakingApp) != address(0));
    }

    function testShouldRevertNotOwner() public {
        vm.expectRevert();
        stakingApp.changeStakingPeriod(2 days);
    }

     function testShouldChangeStakingPeriod() public {
        uint256 stakingPeriodBefore_ = stakingApp.stakingPeriod();
        uint256 newStakingPeriod_ = 2 days;
        vm.prank(owner);
        stakingApp.changeStakingPeriod(newStakingPeriod_);
        uint256 stakingPeriodAfter_ = stakingApp.stakingPeriod();
        assertEq(stakingPeriodAfter_, newStakingPeriod_);
        assertNotEq(stakingPeriodBefore_, stakingPeriodAfter_);
    }

    //test receive ether
    function testShouldReceiveEther() public {
        vm.startPrank(owner);
        vm.deal(owner, 1 ether);
        uint256 amount_ = 1 ether;
        uint256 balanceBefore_ = address(stakingApp).balance;
        (bool success, ) = address(stakingApp).call{value: amount_}("");
        assertTrue(success);
        uint256 balanceAfter_ = address(stakingApp).balance;
        assertEq(balanceAfter_, balanceBefore_ + amount_);
        vm.stopPrank();
    }

    //test deposit
    function testIncorrectAmountShouldRevert() public {
        uint256 incorrectAmount_ = 5 ether;
        vm.expectRevert(IStakingApp.InvalidStakingAmount.selector);
        vm.prank(vm.addr(2));
        stakingApp.depositTokens(incorrectAmount_);
    }

    function testDepositTokens() public {
        address randomUser_ = vm.addr(2);
        uint256 amount_ = fixedStakingAmount;
        vm.startPrank(randomUser_);
        stakingToken.mint(amount_);
        stakingToken.approve(address(stakingApp), amount_);
        stakingApp.depositTokens(amount_);
        uint256 userBalance_ = stakingApp.userBalance(randomUser_);
        assertEq(userBalance_, amount_);
        assertEq(stakingApp.userStakeTimestamp(randomUser_), block.timestamp);
        vm.stopPrank();
    }

    function testUserCannotDepositTwiceTokens() public {
        address randomUser_ = vm.addr(2);
        uint256 amount_ = fixedStakingAmount;
        vm.startPrank(randomUser_);
        stakingToken.mint(amount_);
        stakingToken.approve(address(stakingApp), amount_);
        stakingApp.depositTokens(amount_);
        uint256 userBalance_ = stakingApp.userBalance(randomUser_);
        assertEq(userBalance_, amount_);
        assertEq(stakingApp.userStakeTimestamp(randomUser_), block.timestamp);

        stakingToken.mint(amount_);
        stakingToken.approve(address(stakingApp), amount_);
        vm.expectRevert(IStakingApp.AlreadyStaked.selector);
        stakingApp.depositTokens(amount_);
        vm.stopPrank();
    }

    //test withdraw
    function testWithdrawTokensZeroWithoutDeposit() public {
        vm.expectRevert(IStakingApp.NoTokensToWithdraw.selector);
        vm.prank(vm.addr(2));
        stakingApp.withdrawTokens();
    }

    function testWithdrawTokens() public {
        address randomUser_ = vm.addr(2);
        uint256 amount_ = fixedStakingAmount;
        vm.startPrank(randomUser_);
        stakingToken.mint(amount_);
        stakingToken.approve(address(stakingApp), amount_);
        stakingApp.depositTokens(amount_);

        uint256 userBalanceBefore_ = stakingApp.userBalance(randomUser_);
        assertEq(userBalanceBefore_, amount_);

        stakingApp.withdrawTokens();

        uint256 userBalanceAfter_ = stakingApp.userBalance(randomUser_);
        assertEq(userBalanceAfter_, 0);

        // Check if tokens are transferred back to user
        assertEq(stakingToken.balanceOf(randomUser_), amount_);
        vm.stopPrank();
    }

    //test claim rewards
    function testCannotClaimIfNotStaking() public {
        vm.expectRevert(IStakingApp.NoStakedTokens.selector);
        vm.prank(vm.addr(2));
        stakingApp.claimRewards();
    }

    function testCannotClaimIfNotElapsedStakingPeriod() public {
        address randomUser_ = vm.addr(2);
        uint256 amount_ = fixedStakingAmount;
        vm.startPrank(randomUser_);
        stakingToken.mint(amount_);
        stakingToken.approve(address(stakingApp), amount_);
        stakingApp.depositTokens(amount_);

        vm.expectRevert(IStakingApp.StakingPeriodNotReached.selector);
        stakingApp.claimRewards();
        vm.stopPrank();
    }

    function testClaimRewardsWithoutEther() public {
        address randomUser_ = vm.addr(2);
        uint256 amount_ = fixedStakingAmount;
        vm.startPrank(randomUser_);
        stakingToken.mint(amount_);
        stakingToken.approve(address(stakingApp), amount_);
        stakingApp.depositTokens(amount_);

        // Fast forward time to after the staking period
        vm.warp(block.timestamp + stakingPeriod + 1);

        uint256 userBalanceBefore_ = stakingApp.userBalance(randomUser_);
        assertEq(userBalanceBefore_, amount_);

        vm.expectRevert(IStakingApp.TransferFailed.selector);
        stakingApp.claimRewards();

       vm.stopPrank();
    }

    function testClaimRewards() public {
        address randomUser_ = vm.addr(2);
        uint256 amount_ = fixedStakingAmount;
        vm.startPrank(randomUser_);
        stakingToken.mint(amount_);
        stakingToken.approve(address(stakingApp), amount_);
        stakingApp.depositTokens(amount_);
        vm.stopPrank();

         vm.startPrank(owner);
        vm.deal(owner, 10 ether);
        uint256 amountEth_ = 10 ether;
        uint256 balanceBefore_ = address(stakingApp).balance;
        (bool success, ) = address(stakingApp).call{value: amountEth_}("");
        assertTrue(success);
        uint256 balanceAfter_ = address(stakingApp).balance;
        assertEq(balanceAfter_, balanceBefore_ + amountEth_);
        vm.stopPrank();

        vm.startPrank(randomUser_);
        // Fast forward time to after the staking period
        vm.warp(block.timestamp + stakingPeriod + 1);

        uint256 userBalanceBefore_ = stakingApp.userBalance(randomUser_);
        assertEq(userBalanceBefore_, amount_);

        uint256 rewardAmount_ = (amount_ * rewardPerPeriod) / 100;

        uint256 userEtherBalanceBefore_ = address(randomUser_).balance;

        stakingApp.claimRewards();

        uint256 userEtherBalanceAfter_ = address(randomUser_).balance;
        assertEq(userEtherBalanceAfter_, userEtherBalanceBefore_ + rewardAmount_);
        assertEq(stakingApp.userStakeTimestamp(randomUser_), block.timestamp);
        vm.stopPrank();
    }

}