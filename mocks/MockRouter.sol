// SPDX-License-Identifier: MIT
pragma solidity ^0.8.12;
import "../src/SwapRouterProxyHedera.sol";

interface IERC20Like {
    function transferFrom(address from, address to, uint256 amount) external returns (bool);
}

contract MockRouter is ISwapRouter, IPeripheryPayments {
    address public immutable WHBAR;
    constructor(address _whbar){ WHBAR=_whbar; }
    receive() external payable {}

    function _firstToken(bytes memory path) internal pure returns (address token) {
        require(path.length >= 20, "path short");
        assembly { token := shr(96, mload(add(path, 32))) }
    }
    
    function _lastToken(bytes memory path) internal pure returns (address token) {
        require(path.length >= 20, "path short");
        uint256 lastOffset = 32 + (path.length - 20);
        assembly { token := shr(96, mload(add(path, lastOffset))) }
    }

    function exactInput(ExactInputParams calldata params) external payable override returns (uint256 amountOut) {
        amountOut = params.amountIn;
        address tokenIn = _firstToken(params.path);
        if (tokenIn != WHBAR) {
            require(IERC20Like(tokenIn).transferFrom(msg.sender, address(this), params.amountIn), "pull in");
        }
    }

    function exactOutput(ExactOutputParams calldata params) external payable override returns (uint256 amountIn) {
        amountIn = params.amountOut;
        address tokenIn = _lastToken(params.path); // path reversed -> last = input
        if (tokenIn != WHBAR) {
            require(IERC20Like(tokenIn).transferFrom(msg.sender, address(this), amountIn), "pull in");
        }
    }

    function refundETH() external payable override {
        uint256 b = address(this).balance;
        if (b == 0) return;
        (bool s, ) = msg.sender.call{value: b}("");
        require(s, "refund failed");
    }

    function unwrapWHBAR(uint256 /*amountMinimum*/, address recipient) external payable override {
        uint256 b = address(this).balance;
        if (b == 0) return;
        (bool s, ) = recipient.call{value: b}("");
        require(s, "unwrap failed");
    }
}
