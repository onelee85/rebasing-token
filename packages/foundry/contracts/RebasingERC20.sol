// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import { console2 } from "../lib/forge-std/src/console2.sol";
import "@openzeppelin/contracts/token/ERC20/ERC20.sol";

// Inherits all ERC20 methods, events and errors
contract RebasingERC20 is ERC20 {
    event Rebase(uint256 totalSupply);

    // 所有者状态变量
    address public owner;

    // 用于跟踪重基的比例因子
    uint256 private immutable _initialTotalSupply;
    uint256 private _scalingFactor = 1e18; // 初始缩放因子为1:1

    // onlyOwner修饰符
    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can call this function");
        _;
    }

    // Constructor将总供应量作为参数并分配给所有者
    constructor(uint256 totalSupply) ERC20("Rebasing Token", "RBT") {
        owner = msg.sender;
        _initialTotalSupply = totalSupply;
        _mint(msg.sender, totalSupply);
    }

    // rebase函数，接受一个int256参数来确定重基的数量
    function rebase(int256 supplyDelta) external onlyOwner {
        uint256 currentTotalSupply = totalSupply();

        // 计算新的总供应量
        uint256 newTotalSupply;
        if (supplyDelta > 0) {
            newTotalSupply = currentTotalSupply + uint256(supplyDelta);
        } else {
            // 确保不会下溢
            newTotalSupply = currentTotalSupply - uint256(-supplyDelta);
        }

        // 更新缩放因子
        _scalingFactor = (newTotalSupply * 1e18) / _initialTotalSupply;

        emit Rebase(newTotalSupply);
    }

    // 重写totalSupply函数，返回基于缩放因子的总供应量
    function totalSupply() public view override returns (uint256) {
        return (_initialTotalSupply * _scalingFactor) / 1e18;
    }

    // 重写balanceOf函数，返回基于缩放因子调整后的余额
    function balanceOf(address account) public view override returns (uint256) {
        // 使用内部余额乘以缩放因子并除以1e18得到实际余额
        return (super.balanceOf(account) * _scalingFactor) / 1e18;
    }

    // 重写transfer函数，确保正确处理基于缩放后的余额
    function transfer(address recipient, uint256 amount) public override returns (bool) {
        // 转换为内部余额表示
        uint256 scaledAmount = (amount * 1e18) / _scalingFactor;
        return super.transfer(recipient, scaledAmount);
    }

    // 重写transferFrom函数，确保正确处理基于缩放后的余额
    function transferFrom(address sender, address recipient, uint256 amount) public override returns (bool) {
        // 先检查授权是否足够（使用外部余额表示）
        uint256 currentAllowance = allowance(sender, msg.sender);
        if (currentAllowance != type(uint256).max) {
            require(currentAllowance >= amount, "ERC20: insufficient allowance");
            // 更新授权（使用外部余额表示）
            _approve(sender, msg.sender, currentAllowance - amount);
        }

        // 转换为内部余额表示并执行转账
        uint256 scaledAmount = (amount * 1e18) / _scalingFactor;
        _transfer(sender, recipient, scaledAmount);
        return true;
    }

    // 重写approve函数，allowance不受重基影响（根据测试要求）
    function approve(address spender, uint256 amount) public override returns (bool) {
        return super.approve(spender, amount);
    }

    // 重写allowance函数，直接返回存储的值（不受重基影响）
    function allowance(address owner, address spender) public view override returns (uint256) {
        return super.allowance(owner, spender);
    }
}
