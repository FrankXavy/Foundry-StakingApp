//SDPX-License-Identifier: MIT
pragma solidity 0.8.24;

import "./IStakingApp.sol";
import "../lib/openzeppelin-contracts/contracts/access/Ownable.sol";
import "../lib/openzeppelin-contracts/contracts/token/ERC20/IERC20.sol";
import "../lib/openzeppelin-contracts/contracts/utils/ReentrancyGuard.sol";


// Staking fixed amount ex: 10 tokens 
// Staking period 1 day

contract StakingApp is IStakingApp, Ownable, ReentrancyGuard {

    //variables
    address public stakingToken;
    uint256 public stakingPeriod;
    uint256 public fixedStakingAmount;
    uint256 public rewardPerPeriod = 10; // 10% reward per period
    mapping(address => uint256) public userBalance;
    mapping(address => uint256) public userStakeTimestamp;

    constructor(address stakingToken_, address owner_, uint256 stakingPeriod_, 
    uint256 fixedAmount_, uint256 rewardPerPeriod_)  Ownable(owner_) {
        stakingToken = stakingToken_;
        stakingPeriod = stakingPeriod_;
        fixedStakingAmount = fixedAmount_;
        rewardPerPeriod = rewardPerPeriod_;
    }

    //functions

    //external functions
    // deposit tokens to stake
    function depositTokens(uint256 tokenAmount_) external {
        if (tokenAmount_ != fixedStakingAmount) {
            revert InvalidStakingAmount();
        } else if (userBalance[msg.sender] != 0) {
            revert AlreadyStaked();
        }
        IERC20(stakingToken).transferFrom(msg.sender, address(this), tokenAmount_);
        userBalance[msg.sender] += tokenAmount_;
        userStakeTimestamp[msg.sender] = block.timestamp;
        emit DepositTokens(msg.sender, tokenAmount_);
    }

    // Withdraw
    function withdrawTokens() external {
        uint256 balance = userBalance[msg.sender];
        if (balance == 0) {
            revert NoTokensToWithdraw();
        }
        // Claim rewards before withdrawing
        _claimRewards(msg.sender); 
        // Update state BEFORE the external call (CEI Pattern)
        userBalance[msg.sender] = 0;
        IERC20(stakingToken).transfer(msg.sender, balance);
        emit WithdrawTokens(msg.sender, balance);
    }


    // claim rewards
    function claimRewards() nonReentrant external {
        uint256 userBalance_ = userBalance[msg.sender];
        if (userBalance_ == 0) {
            revert NoStakedTokens();
        } else if (userBalance_ != fixedStakingAmount) {
            revert InvalidStakingAmount();
        }

       _claimRewards(msg.sender);
    }


    //owner feed the contract with ether.
    receive() external payable onlyOwner {
        emit EtherReceived(msg.value);
    }

    //internal functions

    function calculateRewards(uint256 elapsedTime_) internal view returns (uint256) {
        uint256 periodsCompleted = elapsedTime_ / stakingPeriod;
        return ((fixedStakingAmount * rewardPerPeriod)/ 100) * periodsCompleted;
    }

    function _claimRewards(address user) internal {
        uint256 staked = userBalance[user];
        if (staked == 0) return; // If called from withdraw, just exit if nothing staked

        uint256 elapsedTime = block.timestamp - userStakeTimestamp[user];
    
        // Only process if at least one period has passed
        if (elapsedTime >= stakingPeriod) {
            uint256 rewardAmount = calculateRewards(elapsedTime);
            
            // Update state BEFORE the external call (CEI Pattern)
            userStakeTimestamp[user] = block.timestamp;

            (bool success, ) = user.call{value: rewardAmount}("");
            if (!success) revert TransferFailed();
            
            emit ClaimRewards(user, rewardAmount);
        }
    }

    function changeStakingPeriod(uint256 newStakingPeriod_) external onlyOwner {
        stakingPeriod = newStakingPeriod_;
        emit ChangeStakingPeriod(newStakingPeriod_);
    }


}