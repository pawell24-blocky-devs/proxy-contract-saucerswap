// SPDX-License-Identifier: MIT
pragma solidity ^0.8.12;

import {Test} from "forge-std/Test.sol";
import {SwapRouterProxyHedera} from "../src/SwapRouterProxyHedera.sol";
import {MockERC20} from "../mocks/MockERC20.sol";
import {MockWHBAR} from "../mocks/MockWHBAR.sol";
import {MockRouter} from "../mocks/MockRouter.sol";

contract ProxyTest is Test {
    SwapRouterProxyHedera proxy;
    MockRouter router;
    MockWHBAR whbar;
    MockERC20 tokenA;
    MockERC20 tokenB;
    address user = address(0xBEEF);

    function setUp() public {
        vm.deal(user, 100 ether); // HBAR~ETH

        whbar = new MockWHBAR();
        router = new MockRouter(address(whbar));
        proxy = new SwapRouterProxyHedera(address(router), address(whbar));

        tokenA = new MockERC20("TokenA", "TKA", 6, 1_000_000e6);
        tokenB = new MockERC20("TokenB", "TKB", 6, 1_000_000e6);

        tokenA.transfer(user, 100_000e6);
    }

    // helper path [token, fee(3B), token]
    function _path(address t0, uint24 fee, address t1) internal pure returns (bytes memory) {
        return abi.encodePacked(t0, bytes3(fee), t1);
    }

    function test_swapExactHBARForTokens() public {
        vm.startPrank(user);
        bytes memory path = _path(address(whbar), 500, address(tokenA));
        uint256 out = proxy.swapExactHBARForTokens{value: 1 ether}(path, user, block.timestamp + 1000, 0);
        vm.stopPrank();

        assertEq(out, 1 ether);
        assertEq(address(proxy).balance, 0);
    }

    function test_swapHBARForExactTokens() public {
        vm.startPrank(user);
        bytes memory pathRev = _path(address(tokenA), 500, address(whbar)); // reversed: out token first
        uint256 inAmt = proxy.swapHBARForExactTokens{value: 1 ether}(pathRev, user, block.timestamp + 1000, 0.5 ether, 1 ether);
        vm.stopPrank();
        assertEq(inAmt, 0.5 ether);
    }

    function test_swapExactTokensForTokens() public {
        vm.startPrank(user);
        tokenA.approve(address(proxy), 1_000e6);
        bytes memory path = _path(address(tokenA), 500, address(tokenB));
        uint256 out = proxy.swapExactTokensForTokens(address(tokenA), 1_000e6, path, user, block.timestamp + 1000, 0);
        vm.stopPrank();

        assertEq(out, 1_000e6);
        assertEq(tokenA.allowance(address(proxy), address(router)), 0);
    }

    function test_swapTokensForExactTokens_withRefund() public {
        vm.startPrank(user);
        tokenA.approve(address(proxy), 10_000e6);
        bytes memory pathRev = _path(address(tokenB), 500, address(tokenA)); // reversed
        uint256 usedIn = proxy.swapTokensForExactTokens(address(tokenA), 10_000e6, pathRev, user, block.timestamp + 1000, 3_000e6);
        vm.stopPrank();

        assertEq(usedIn, 3_000e6);
        assertEq(tokenA.allowance(address(proxy), address(router)), 0);
        assertEq(tokenA.balanceOf(address(proxy)), 0); // nic nie zostaje na proxy
    }

    function test_swapExactTokensForHBAR_withUnwrap() public {
        vm.startPrank(user);
        tokenA.approve(address(proxy), 5_000e6);
        bytes memory path = _path(address(tokenA), 500, address(whbar));
        // mock unwrap wysyła swój balans HBAR → dolej paliwa:
        vm.deal(address(router), 1 ether);

        uint256 balBefore = user.balance;
        uint256 outTinybar = proxy.swapExactTokensForHBAR(address(tokenA), 5_000e6, path, user, block.timestamp + 1000, 0);
        vm.stopPrank();

        assertEq(outTinybar, 5_000e6);
        assertGt(user.balance, balBefore, "HBAR received via unwrap");
    }

    function test_swapTokensForExactHBAR_withUnwrap_andRefundTokenIn() public {
        vm.startPrank(user);
        tokenA.approve(address(proxy), 10_000e6);
        bytes memory pathRev = _path(address(whbar), 500, address(tokenA)); // reversed: first=WHBAR
        vm.deal(address(router), 1 ether); // paliwo dla unwrap

        uint256 balBefore = user.balance;
        uint256 usedIn = proxy.swapTokensForExactHBAR(address(tokenA), 10_000e6, pathRev, user, block.timestamp + 1000, 3_000e6);
        vm.stopPrank();

        assertEq(usedIn, 3_000e6);
        assertGt(user.balance, balBefore, "HBAR received via unwrap");
        assertEq(tokenA.allowance(address(proxy), address(router)), 0);
    }
}