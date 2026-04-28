// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

/// @title A Fixed-Amount Staking Contract with Ether Rewards
/// @author fflores
/// @notice This contract allows users to stake a fixed amount of ERC20 tokens for a set period to earn ETH rewards.
/// @dev Implements Ownable for administration and ReentrancyGuard for security.
interface IStakingApp {
    
    // --- Errors ---

    /// @notice Thrown when a user attempts to stake an amount other than the fixed requirement.
    error InvalidStakingAmount();
    /// @notice Thrown when a user tries to deposit while they already have an active stake.
    error AlreadyStaked();
    /// @notice Thrown when attempting to withdraw with a zero balance.
    error NoTokensToWithdraw();
    /// @notice Thrown when attempting to claim rewards without any staked tokens.
    error NoStakedTokens();
    /// @notice Thrown when the elapsed time since the last claim/deposit is less than the staking period.
    error StakingPeriodNotReached();
    /// @notice Thrown when the Ether transfer to the user fails.
    error TransferFailed();

    // --- Events ---

    /// @notice Emitted when the owner updates the required staking duration.
    /// @param newStakingPeriod The new duration in seconds.
    event ChangeStakingPeriod(uint256 newStakingPeriod);

    /// @notice Emitted when a user successfully stakes tokens.
    /// @param user The address of the staker.
    /// @param amount The amount of tokens deposited.
    event DepositTokens(address indexed user, uint256 amount);

    /// @notice Emitted when a user withdraws their principal staking balance.
    /// @param user The address of the staker.
    /// @param amount The amount of tokens withdrawn.
    event WithdrawTokens(address indexed user, uint256 amount);

    /// @notice Emitted when a user claims their accumulated Ether rewards.
    /// @param user The address of the staker.
    /// @param rewardAmount The amount of ETH (in wei) sent to the user.
    event ClaimRewards(address indexed user, uint256 rewardAmount);

    /// @notice Emitted when the contract receives ETH to fund the reward pool.
    /// @param amount The amount of ETH received.
    event EtherReceived(uint256 amount);

    // --- External Functions ---

    /// @notice Deposits the fixed token amount to start staking.
    /// @dev Requires approval from the ERC20 token contract.
    /// @param tokenAmount_ The exact amount of tokens to stake.
    function depositTokens(uint256 tokenAmount_) external;

    /// @notice Withdraws the user's staked tokens.
    /// @dev Does not automatically claim rewards.
    function withdrawTokens() external;

    /// @notice Claims accumulated Ether rewards based on completed staking periods.
    /// @dev Updates the user's timestamp to the current time to reset the period.
    function claimRewards() external;

    /// @notice Updates the duration of a single staking period.
    /// @dev Only callable by the contract owner.
    /// @param newStakingPeriod_ The new duration in seconds.
    function changeStakingPeriod(uint256 newStakingPeriod_) external;
}
