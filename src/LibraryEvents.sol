// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

event BookAdded(uint256 indexed id, string title, string author);
event BookBorrowed(uint256 indexed id);
event BookReturned(uint256 indexed id);
