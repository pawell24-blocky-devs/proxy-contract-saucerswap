// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Script.sol";

interface IERC20 {
    function approve(address spender, uint256 amount) external returns (bool);
    function allowance(address owner, address spender) external view returns (uint256);
}

interface ITokenSwapProxy {
    function swapExactTokensForHBAR(
        address tokenIn,
        uint256 amountIn,
        bytes calldata pathToWHBAR,
        address finalRecipient,
        uint256 deadline,
        uint256 minTinybar
    ) external returns (uint256 amountOutTinybar);
}

contract SwapExactTokensForHBARScript is Script {
    function run() external {
        console2.log("=== swapExactTokensForHBAR START ===");

        address proxy = vm.envAddress("PROXY");
        address tokenIn = vm.envAddress("TOKEN_IN");
        bytes memory pathToWHBAR = vm.envBytes("PATH_TO_WHBAR");
        address finalRecipient = vm.envAddress("FINAL_RECIPIENT");
        uint256 deadline = vm.envUint("DEADLINE");
        uint256 amountIn = vm.envUint("AMOUNT_IN");
        uint256 minTinybar = vm.envUint("MIN_TINYBAR");

        console2.log("> Proxy:           ", proxy);
        console2.log("> TokenIn:         ", tokenIn);
        console2.log("> AmountIn:        ", amountIn);
        console2.log("> FinalRecipient:  ", finalRecipient);
        console2.log("> Deadline:        ", deadline);
        console2.log("> MinTinybar:      ", minTinybar);
        console2.log("> Path len:        ", pathToWHBAR.length);

        vm.startBroadcast();

        address sender = msg.sender;
        console2.log("> Sender (broadcaster):", sender);

        uint256 allowance = IERC20(tokenIn).allowance(sender, proxy);
        console2.log("> Current allowance:", allowance);

        if (allowance < amountIn) {
            console2.log(">>> Allowance too low, approving...");

            uint256 approveAmount = amountIn;
            bool ok = IERC20(tokenIn).approve(proxy, approveAmount);
            require(ok, "approve failed");

            console2.log(">>> Approve done, amount:", approveAmount);
        } else {
            console2.log(">>> Allowance OK");
        }

        console2.log("=== Calling swapExactTokensForHBAR ===");

        uint256 amountOutTinybar = ITokenSwapProxy(proxy).swapExactTokensForHBAR(
            tokenIn,
            amountIn,
            pathToWHBAR,
            finalRecipient,
            deadline,
            minTinybar
        );

        console2.log("=== Swap finished, amountOutTinybar ===", amountOutTinybar);

        vm.stopBroadcast();

        console2.log("=== DONE ===");
    }
}
