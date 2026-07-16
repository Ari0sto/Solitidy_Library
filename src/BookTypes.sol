// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

enum BookStatus {
    Available,
    Borrowed
}

struct Book {
    uint256 id;
    string title;
    string author;
    BookStatus status;
}
