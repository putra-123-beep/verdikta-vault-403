// SPDX-License-Identifier: MIT
pragma solidity ^0.8.23;

/// @title SimpleVault
/// @notice A minimal ETH vault. Users deposit ETH and may withdraw their full
/// balance at any time. Intended invariant (see README.md): a withdrawal must
/// reduce the caller's recorded balance to zero BEFORE any ETH is sent, so one
/// deposit can never be withdrawn more than once.
contract SimpleVault {
    mapping(address => uint256) public balances;

    event Deposited(address indexed user, uint256 amount);
    event Withdrawn(address indexed user, uint256 amount);

    function deposit() external payable {
        require(msg.value > 0, "zero deposit");
        balances[msg.sender] += msg.value;
        emit Deposited(msg.sender, msg.value);
    }

    function withdraw() external {
        uint256 amount = balances[msg.sender];
        require(amount > 0, "nothing to withdraw");
        // BUG (intentional, this is the staked finding): the external call
        // happens BEFORE balances[msg.sender] is set to zero, so a caller
        // whose fallback re-enters withdraw() can drain the vault.
        (bool ok, ) = msg.sender.call{value: amount}("");
        require(ok, "send failed");
        balances[msg.sender] = 0;
        emit Withdrawn(msg.sender, amount);
    }

    function totalHeld() external view returns (uint256) {
        return address(this).balance;
    }
}
