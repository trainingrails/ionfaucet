// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
// IonFaucet — USDC faucet with 24h cooldown
contract IonFaucet {
    address public owner;
    uint256 public dripAmount = 0.01 ether;
    uint256 public cooldown   = 24 hours;
    mapping(address => uint256) public lastDrip;
    uint256 public totalDripped;
    uint256 public totalRequests;
    event Dripped(address indexed to, uint256 amount);
    event Funded(address indexed from, uint256 amount);
    constructor() { owner = msg.sender; }
    modifier onlyOwner() { require(msg.sender == owner, "Not owner"); _; }
    function drip() external {
        require(block.timestamp >= lastDrip[msg.sender] + cooldown, "Cooldown active");
        require(address(this).balance >= dripAmount, "Faucet empty");
        lastDrip[msg.sender]  = block.timestamp;
        totalDripped += dripAmount;
        totalRequests++;
        payable(msg.sender).transfer(dripAmount);
        emit Dripped(msg.sender, dripAmount);
    }
    function fund() external payable { emit Funded(msg.sender, msg.value); }
    function setDripAmount(uint256 amt) external onlyOwner { dripAmount = amt; }
    function setCooldown(uint256 cd) external onlyOwner  { cooldown = cd; }
    function faucetBalance() external view returns (uint256) { return address(this).balance; }
    function canDrip(address user) external view returns (bool) {
        return block.timestamp >= lastDrip[user] + cooldown && address(this).balance >= dripAmount;
    }
    receive() external payable { emit Funded(msg.sender, msg.value); }
}