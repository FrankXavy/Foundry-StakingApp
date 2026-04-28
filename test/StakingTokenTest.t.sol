//SDPX-License-Identifier: MIT
pragma solidity 0.8.24;

import "forge-std/Test.sol";
import "../src/StakingToken.sol";


contract StakingTokenTest is Test{
    StakingToken public stakingToken;
    
    function setUp() public {
        stakingToken = new StakingToken("Staking Token", "STK");
    }

    function testMint() public {
        uint256 amount_ = 1 ether;
        assertEq(stakingToken.balanceOf(address(this)), 0);
        stakingToken.mint(amount_);
        assertEq(stakingToken.balanceOf(address(this)), amount_);
    }


}