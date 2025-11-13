// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/// @title MyTokenV2 — Better and Secure ERC20
/// @dev Developed following OpenZeppelin's standards

contract MyTokenV2 {
    string public name = "MyToken";
    string public symbol = "MTK";
    uint8 public decimals = 18;
    uint256 public totalSupply;

    mapping(address => uint256) public balanceOf;
    mapping(address => mapping(address => uint256)) public allowance;

    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);

    constructor(uint256 _initialSupply) {
        totalSupply = _initialSupply * (10 ** uint256(decimals));
        balanceOf[msg.sender] = totalSupply;
        // The address(0) for 'from' typically signifies a minting event
        emit Transfer(address(0), msg.sender, totalSupply);
    }

    /// @notice Transfer Token
    function transfer(address _to, uint256 _value) public returns (bool success) {
        // FIX 1: Ensure the recipient address is not zero
        require(_to != address(0), "Transfer to zero address");
        // FIX 2: Ensure the sender has sufficient balance
        require(balanceOf[msg.sender] >= _value, "Not enough tokens");

        // NOTE: In Solidity 0.8+, overflow/underflow checks are automatic and safe
        balanceOf[msg.sender] -= _value;
        balanceOf[_to] += _value;
        emit Transfer(msg.sender, _to, _value);
        return true;
    }

    /*
    // OLD/VULNERABLE APPROVE FUNCTION
    // This function is removed to prevent the ERC20 Race Condition vulnerability
    // Users should rely on increaseAllowance() and decreaseAllowance() for safe allowance management.
    function approve(address _spender, uint256 _value) public returns (bool success) {
        allowance[msg.sender][_spender] = _value;
        emit Approval(msg.sender, _spender, _value);
        return true;
    }
    */

    /// @notice Safe way to increase allowance
    function increaseAllowance(address _spender, uint256 _addedValue) public returns (bool) {
        // NOTE: No require check needed here for overflow as it is handled by Solidity 0.8+
        allowance[msg.sender][_spender] += _addedValue;
        emit Approval(msg.sender, _spender, allowance[msg.sender][_spender]);
        return true;
    }

    /// @notice Safe way to decrease allowance
    function decreaseAllowance(address _spender, uint256 _subtractedValue) public public returns (bool) {
        uint256 current = allowance[msg.sender][_spender];

        // FIX 3: Revert if reduction value is greater than current allowance
        require(current >= _subtractedValue, "Decreased allowance below zero");
        
        // NOTE: In Solidity 0.8+, the subtraction is safe
        uint256 newAllowance = current - _subtractedValue;

        allowance[msg.sender][_spender] = newAllowance;
        emit Approval(msg.sender, _spender, newAllowance);
        return true;
    }

    /// @notice Transfer Approved Tokens
    function transferFrom(address _from, address _to, uint256 _value) public returns (bool success) {
        require(_to != address(0), "Transfer to zero address");
        require(_from != address(0), "Transfer from zero address"); // Added explicit check for _from address
        require(balanceOf[_from] >= _value, "Not enough balance");

        uint256 currentAllowance = allowance[_from][msg.sender];

        // FIX 4: Check if allowance is exactly max value (infinite approval). If so, skip subtraction.
        // If it's not infinite, ensure enough allowance and safely deduct the amount.
        if (currentAllowance != type(uint256).max) {
            require(currentAllowance >= _value, "Not approved enough");
            allowance[_from][msg.sender] = currentAllowance - _value;
        }
        
        // NOTE: Balances updates are safe due to automatic overflow/underflow checks
        balanceOf[_from] -= _value;
        balanceOf[_to] += _value;
        emit Transfer(_from, _to, _value);
        return true;
    }
}
