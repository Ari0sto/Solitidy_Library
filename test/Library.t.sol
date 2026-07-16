// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/Library.sol";

contract LibraryTest is Test {
    Library public lib;

    event BookAdded(uint256 indexed id, string title, string author);
    event BookBorrowed(uint256 indexed id);
    event BookReturned(uint256 indexed id);

    function setUp() public {
        lib = new Library();
    }

    function test_AddBook() public {
        // Проверка, что событие BookAdded будет сгенерировано
        vm.expectEmit(true, false, false, true);
        emit BookAdded(1, "White Fang", "Jack London");

        lib.addBook("White Fang", "Jack London");
        assertEq(lib.getTotalBooks(), 1);
    }

    function test_GetBook() public {
        lib.addBook("White Fang", "Jack London");
        Book memory b = lib.getBook(1);

        assertEq(b.title, "White Fang");
        assertEq(b.author, "Jack London");
        assertEq(uint256(b.status), uint256(BookStatus.Available));
    }

    function test_BorrowBook() public {
        lib.addBook("White Fang", "Jack London");

        // Проверка, что событие BookBorrowed будет сгенерировано
        vm.expectEmit(true, false, false, true);
        emit BookBorrowed(1);

        lib.borrowBook(1);
        Book memory b = lib.getBook(1);
        assertEq(uint256(b.status), uint256(BookStatus.Borrowed));
    }

    function test_ReturnBook() public {
        lib.addBook("White Fang", "Jack London");
        lib.borrowBook(1);

        // Проверка, что событие BookReturned будет сгенерировано
        vm.expectEmit(true, false, false, true);
        emit BookReturned(1);

        lib.returnBook(1);
        Book memory b = lib.getBook(1);
        assertEq(uint256(b.status), uint256(BookStatus.Available));
    }

    function test_RevertWhen_BorrowingAlreadyBorrowedBook() public {
        lib.addBook("White Fang", "Jack London");
        lib.borrowBook(1);

        vm.expectRevert(BookAlreadyBorrowed.selector);
        lib.borrowBook(1); // Попытка взять уже взятую книгу
    }

    function test_RevertWhen_ReturningAlreadyAvailableBook() public {
        lib.addBook("White Fang", "Jack London");

        vm.expectRevert(BookAlreadyInLibrary.selector);
        lib.returnBook(1); // Попытка вернуть книгу, которая уже в библиотеке
    }

    function test_RevertWhen_BookNotFound() public {
        vm.expectRevert(BookNotFound.selector);
        lib.getBook(999); // Попытка получить несуществующую книгу
    }

    function test_GetAllBooks() public {
        lib.addBook("White Fang", "Jack London");
        lib.addBook("Transformation", "Franz Kafka");

        Book[] memory allBooks = lib.getAllBooks();

        assertEq(allBooks.length, 2);
        assertEq(allBooks[0].title, "White Fang");
        assertEq(allBooks[1].title, "Transformation");
    }
}
