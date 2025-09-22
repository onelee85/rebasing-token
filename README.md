# Rebasing Token

一个基于 Solidity 的可再平衡 ERC20 代币实现。

## 目录

- [项目概述](#项目概述)
- [功能特性](#功能特性)
- [工作原理](#工作原理)
- [安装](#安装)
- [部署](#部署)
- [测试](#测试)
- [使用方法](#使用方法)
- [合约接口](#合约接口)
- [许可证](#许可证)

## 项目概述

Rebasing Token 是一个实现了 ERC20 标准的智能合约，具有自动调整供应量的功能。这种再平衡机制可以用于各种 DeFi 应用场景，如算法稳定币、指数基金代币等。

该项目基于 Scaffold-ETH 2 构建，使用 Foundry 进行开发和测试。

## 功能特性

- ✅ 完整的 ERC20 兼容性
- 🔧 所有权控制机制
- 📈 供应量再平衡功能
- 📊 自动余额调整
- 🛡️ 事件日志记录

## 工作原理

再平衡代币通过调整总供应量来影响所有持币者的余额比例：

1. 合约所有者可以调用 `rebase()` 函数来增加或减少总供应量
2. 当供应量变化时，所有持币者的余额会按相同比例自动调整
3. 例如：如果总供应量从 1000 万减少到 100 万，持币者余额会自动减少到原来的 1/10
4. 代币授权（allowances）在再平衡过程中保持不变

## 安装

### 环境要求

- [Node.js (>= v20.18.3)](https://nodejs.org/en/download/)
- [Yarn (v1 或 v2+)](https://yarnpkg.com/getting-started/install)
- [Git](https://git-scm.com/downloads)

### 安装步骤

```bash
# 克隆项目
git clone <repository-url>
cd rebasing-token

# 安装依赖
yarn install
```

## 部署

### 本地部署

```bash
# 启动本地测试链
yarn chain

# 在新终端中部署合约
yarn deploy
```

### 测试网部署

```bash
# 生成钱包（如果尚未创建）
yarn generate

# 查看账户信息
yarn account

# 部署到测试网（以 Sepolia 为例）
yarn deploy --network sepolia

# 验证合约
yarn verify --network sepolia
```

## 测试

运行合约测试：

```bash
# 运行所有测试
yarn foundry:test

# 运行特定测试并显示详细日志
yarn foundry:test -vvvv --match-test "TestName"
```

## 使用方法

### 启动前端界面

```bash
# 启动本地测试链（如果尚未运行）
yarn chain

# 部署合约
yarn deploy

# 启动前端应用
yarn start
```

访问 `http://localhost:3000` 查看交互界面。

### 合约交互

1. 部署时指定初始供应量
2. 合约所有者可以调用 `rebase()` 函数调整供应量
3. 用户余额会根据供应量变化自动调整

## 合约接口

### 构造函数

```solidity
constructor(uint256 totalSupply)
```

参数：

- `totalSupply`: 初始供应量

### 核心方法

#### rebase

```solidity
function rebase(int256 amount) external onlyOwner
```

调整代币供应量。

参数：

- `amount`: 调整数量（正数增加供应量，负数减少供应量）

事件：

- `Rebase(uint256 totalSupply)`: 再平衡后触发，返回新的总供应量

### 访问控制

- 合约部署者自动成为所有者
- 只有所有者可以调用 `rebase()` 方法

## 许可证

MIT License

## 参考资料

- [Ampleforth Protocol Documentation](https://docs.ampleforth.org/)
- [OpenZeppelin ERC20 Implementation](https://github.com/OpenZeppelin/openzeppelin-contracts)
- [Scaffold-ETH 2 Documentation](https://docs.scaffoldeth.io)
