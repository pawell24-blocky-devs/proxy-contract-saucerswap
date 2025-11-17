// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Script.sol";

interface IERC20 {
    function approve(address spender, uint256 amount) external returns (bool);
}

interface ITokenSwapProxy {
    function swapTokensForExactTokens(
        address tokenIn,
        uint256 amountInMaximum,
        bytes calldata pathReversed,
        address recipient,
        uint256 deadline,
        uint256 amountOut
    ) external returns (uint256 amountIn);
}

contract SwapTokensForExactTokensScript is Script {
    function run() external {
        console2.log("=== swapTokensForExactTokens START ===");

        address proxy = vm.envAddress("PROXY");
        address tokenIn = vm.envAddress("TOKEN_IN");
        address tokenOut = vm.envAddress("TOKEN_OUT");
        uint256 feeUint = vm.envUint("FEE"); // 1500
        uint256 amountInMaximum = vm.envUint("AMOUNT_IN_MAXIMUM");
        uint256 amountOut = vm.envUint("AMOUNT_OUT");
        address recipient = vm.envAddress("RECIPIENT");
        uint256 deadline = vm.envUint("DEADLINE");

        uint24 fee = uint24(feeUint);

        bytes memory pathReversed = abi.encodePacked(tokenOut, fee, tokenIn);

        console2.log("> Proxy:            ", proxy);
        console2.log("> TokenIn:          ", tokenIn);
        console2.log("> TokenOut:         ", tokenOut);
        console2.log("> Fee:              ", fee);
        console2.log("> AmountInMaximum:  ", amountInMaximum);
        console2.log("> AmountOut:        ", amountOut);
        console2.log("> Recipient:        ", recipient);
        console2.log("> Deadline:         ", deadline);
        console2.log("> PathReversed len: ", pathReversed.length);

        vm.startBroadcast();

        address sender = msg.sender;
        console2.log("> Sender (broadcaster):", sender);

        console2.log(">>> Approving TOKEN_IN for PROXY up to amountInMaximum...");
        bool ok = IERC20(tokenIn).approve(proxy, amountInMaximum);
        require(ok, "approve failed");
        console2.log(">>> Approve done.");

        console2.log(">>> Calling swapTokensForExactTokens on PROXY...");

        uint256 amountIn = ITokenSwapProxy(proxy).swapTokensForExactTokens(
            tokenIn,
            amountInMaximum,
            pathReversed,
            recipient,
            deadline,
            amountOut
        );

        console2.log(">>> Swap finished, amountIn actually spent:", amountIn);

        vm.stopBroadcast();

        console2.log("=== DONE ===");
    }
}
