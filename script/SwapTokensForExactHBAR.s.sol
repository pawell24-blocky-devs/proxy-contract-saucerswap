// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Script.sol";

interface IERC20 {
    function approve(address spender, uint256 amount) external returns (bool);
    function allowance(address owner, address spender) external view returns (uint256);
    function balanceOf(address owner) external view returns (uint256);
}

interface ITokenSwapProxy {
    function swapTokensForExactHBAR(
        address tokenIn,
        uint256 amountInMaximum,
        bytes calldata pathReversedToWHBAR,
        address finalRecipient,
        uint256 deadline,
        uint256 amountOutTinybar
    ) external returns (uint256 amountIn);
}

contract SwapTokensForExactHBARScript is Script {
    function run() external {
        console2.log("=== swapTokensForExactHBAR START ===");

        address proxy = vm.envAddress("PROXY");
        address tokenIn = vm.envAddress("TOKEN_IN");
        address whbar = vm.envAddress("WHBAR");
        uint256 feeUint = vm.envUint("FEE");
        uint256 amountInMaximum = vm.envUint("AMOUNT_IN_MAXIMUM");
        uint256 amountOutTinybar = vm.envUint("AMOUNT_OUT_TINYBAR");
        address finalRecipient = vm.envAddress("FINAL_RECIPIENT");
        uint256 deadline = vm.envUint("DEADLINE");

        uint24 fee = uint24(feeUint);

        bytes memory pathReversed = abi.encodePacked(whbar, fee, tokenIn);

        console2.log("> Proxy:            ", proxy);
        console2.log("> TokenIn:          ", tokenIn);
        console2.log("> WHBAR:            ", whbar);
        console2.log("> Fee:              ", fee);
        console2.log("> AmountInMaximum:  ", amountInMaximum);
        console2.log("> AmountOutTinybar: ", amountOutTinybar);
        console2.log("> FinalRecipient:   ", finalRecipient);
        console2.log("> Deadline:         ", deadline);
        console2.log("> PathReversed len: ", pathReversed.length);

        vm.startBroadcast();

        address sender = msg.sender;
        console2.log("> Sender (broadcaster):", sender);

        uint256 bal = IERC20(tokenIn).balanceOf(sender);
        console2.log("> Current balance TOKEN_IN:", bal);
        require(bal >= amountInMaximum, "balance < amountInMaximum");

        uint256 allowance = IERC20(tokenIn).allowance(sender, proxy);
        console2.log("> Current allowance:", allowance);

        if (allowance < amountInMaximum) {
            console2.log(">>> Allowance too low, approving PROXY...");

            uint256 approveAmount = 1_000_000_000_000_000_000;
            bool ok = IERC20(tokenIn).approve(proxy, approveAmount);
            require(ok, "approve failed");

            console2.log(">>> Approve done, amount:", approveAmount);
        } else {
            console2.log(">>> Allowance OK");
        }

        console2.log("=== Calling swapTokensForExactHBAR ===");

        uint256 amountIn = ITokenSwapProxy(proxy).swapTokensForExactHBAR(
            tokenIn,
            amountInMaximum,
            pathReversed,
            finalRecipient,
            deadline,
            amountOutTinybar
        );

        console2.log("=== Swap finished, amountIn actually spent:", amountIn);

        vm.stopBroadcast();

        console2.log("=== DONE ===");
    }
}
