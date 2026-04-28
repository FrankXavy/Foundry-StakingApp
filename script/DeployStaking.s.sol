// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "forge-std/Script.sol";
import "../src/StakingApp.sol";
import "../src/StakingToken.sol";

contract DeployStaking is Script {
    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        vm.startBroadcast(deployerPrivateKey);

        // Deploy StakingToken first
        StakingToken stakingToken = new StakingToken();
        stakingToken.transferOwnership(msg.sender);

        // Deployment parameters
        address stakingTokenAddress = address(stakingToken);
        address owner = msg.sender;
        uint256 stakingPeriod = 1 days;
        uint256 fixedAmount = 10e18; // 10 tokens with 18 decimals
        uint256 rewardPerPeriod = 10; // 10% reward per period

        // Deploy StakingApp
        StakingApp stakingApp = new StakingApp(
            stakingTokenAddress,
            owner,
            stakingPeriod,
            fixedAmount,
            rewardPerPeriod
        );

        // Fund the staking pool with ETH for rewards
        (bool success, ) = payable(address(stakingApp)).call{value: 1 ether}("");
        require(success, "Failed to fund staking pool");

        vm.stopBroadcast();

        // Log deployment addresses
        console.log("StakingToken deployed at:", stakingTokenAddress);
        console.log("StakingApp deployed at:", address(stakingApp));
    }
}