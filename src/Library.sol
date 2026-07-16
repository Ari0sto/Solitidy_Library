// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

// imports
import {Book, BookStatus} from "./BookTypes.sol";
import "./LibraryEvents.sol";
import "./LibraryErrors.sol";

contract Library {
    // Счетчик для айдишников книг
    uint256 private _nextBookId = 1;

    // Маппинг для хранения книг по их айдишникам
    mapping(uint256 => Book) public books;

    // массив всех айдишников книг
    uint256[] public bookIds;

    // проверка создания книги исп модификатор
    modifier bookExists(uint256 id) {
        if (books[id].id == 0) {
            revert BookNotFound();
        }
        _;
    }

    // функция добавления книги
    function addBook(string memory title, string memory author) external {
        uint256 newId = _nextBookId++;

        books[newId] = Book(newId, title, author, BookStatus.Available);
        bookIds.push(newId);

        emit BookAdded(newId, title, author);
    }

    function getBook(uint256 id) public view bookExists(id) returns (Book memory) {
        return books[id];
    }

    // функция для взятия книги
    function borrowBook(uint256 id) external bookExists(id) {
        if (books[id].status == BookStatus.Borrowed) {
            revert BookAlreadyBorrowed();
        }

        books[id].status = BookStatus.Borrowed;
        emit BookBorrowed(id);
    }

    // функция для возврата книги
    function returnBook(uint256 id) external bookExists(id) {
        if (books[id].status == BookStatus.Available) {
            revert BookAlreadyInLibrary();
        }

        books[id].status = BookStatus.Available;
        emit BookReturned(id);
    }

    function getTotalBooks() external view returns (uint256) {
        return bookIds.length;
    }

    // получение списка всех книг
    function getAllBooks() external view returns (Book[] memory) {
        Book[] memory allBooks = new Book[](bookIds.length);

        for (uint256 i = 0; i < bookIds.length; i++) {
            allBooks[i] = books[bookIds[i]];
        }

        return allBooks;
    }
}
