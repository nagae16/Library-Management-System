-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Nov 29, 2026 at 09:32 PM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `library_management`
--

DELIMITER $$
--
-- Procedures
--
DROP PROCEDURE IF EXISTS `issue_book`$$
CREATE DEFINER=`root`@`localhost` PROCEDURE `issue_book` (IN `p_book_id` INT, IN `p_user_id` INT, IN `p_member_id` INT, IN `p_issue_date` DATE, IN `p_due_date` DATE)   BEGIN
    DECLARE v_availability VARCHAR(200);
    DECLARE v_book_count INT DEFAULT 0;
    DECLARE v_user_count INT DEFAULT 0;
    DECLARE v_member_count INT DEFAULT 0;
    DECLARE v_active_count INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    -- Validate input dates
    IF p_issue_date IS NULL OR p_due_date IS NULL
       OR p_due_date <= p_issue_date THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid issue or due date';
    END IF;

    -- Check whether book exists
    SELECT COUNT(*)
    INTO v_book_count
    FROM books
    WHERE book_id = p_book_id;

    IF v_book_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Book does not exist';
    END IF;

    -- Lock book record
    SELECT availability
    INTO v_availability
    FROM books
    WHERE book_id = p_book_id
    FOR UPDATE;

    -- Check user exists
    SELECT COUNT(*)
    INTO v_user_count
    FROM users
    WHERE user_id = p_user_id;

    IF v_user_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'User does not exist';
    END IF;

    -- Check member exists
    SELECT COUNT(*)
    INTO v_member_count
    FROM members
    WHERE member_id = p_member_id;

    IF v_member_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Member does not exist';
    END IF;

    -- Check book availability
    IF v_availability IS NULL
       OR v_availability <> 'Available' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Book is not available';
    END IF;

    -- Prevent duplicate active borrowing
    SELECT COUNT(*)
    INTO v_active_count
    FROM lending
    WHERE book_id = p_book_id
    AND status = 'Borrowed';

    IF v_active_count > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Book is already borrowed';
    END IF;

    -- Insert borrowing record
    INSERT INTO lending (
        book_id,
        user_id,
        member_id,
        issue_date,
        due_date,
        return_date,
        status
    )
    VALUES (
        p_book_id,
        p_user_id,
        p_member_id,
        p_issue_date,
        p_due_date,
        NULL,
        'Borrowed'
    );

    -- Update book availability
    UPDATE books
    SET availability = 'Borrowed'
    WHERE book_id = p_book_id;

    COMMIT;

END$$

DROP PROCEDURE IF EXISTS `return_book`$$
CREATE DEFINER=`root`@`localhost` PROCEDURE `return_book` (IN `p_lending_id` INT, IN `p_return_date` DATE)   BEGIN
    DECLARE v_book_id INT;
    DECLARE v_status VARCHAR(20);
    DECLARE v_issue_date DATE;
    DECLARE v_lending_count INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    -- Validate return date
    IF p_return_date IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Return date cannot be NULL';
    END IF;

    -- Check lending record exists
    SELECT COUNT(*)
    INTO v_lending_count
    FROM lending
    WHERE lending_id = p_lending_id;

    IF v_lending_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lending record does not exist';
    END IF;

    -- Lock and retrieve lending record
    SELECT book_id, status, issue_date
    INTO v_book_id, v_status, v_issue_date
    FROM lending
    WHERE lending_id = p_lending_id
    FOR UPDATE;

    -- Check borrowing status
    IF v_status <> 'Borrowed' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Book is already returned or not borrowed';
    END IF;

    -- Validate return date
    IF p_return_date < v_issue_date THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Return date cannot be before issue date';
    END IF;

    -- Update lending record
    UPDATE lending
    SET
        return_date = p_return_date,
        status = 'Returned'
    WHERE lending_id = p_lending_id;

    -- Update book availability
    UPDATE books
    SET availability = 'Available'
    WHERE book_id = v_book_id;

    COMMIT;

END$$

DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `books`
--

DROP TABLE IF EXISTS `books`;
CREATE TABLE `books` (
  `book_id` int(8) NOT NULL,
  `title` varchar(150) NOT NULL,
  `author` varchar(150) NOT NULL,
  `price` decimal(10,2) NOT NULL,
  `published_year` smallint(6) NOT NULL,
  `availability` enum('Available','Borrowed') NOT NULL DEFAULT 'Available',
  `category_id` int(11) NOT NULL
) ;

--
-- Dumping data for table `books`
--

INSERT INTO `books` (`book_id`, `title`, `author`, `price`, `published_year`, `availability`, `category_id`) VALUES
(103, 'Javascript guide', 'David Flanagan', 800.00, 2008, 'Borrowed', 4),
(105, 'React Basics', 'John Smith', 500.00, 2010, 'Borrowed', 4),
(106, 'Java', 'James Gosling', 450.00, 2005, 'Borrowed', 1),
(108, 'HTML & CSS', 'Jon Duckett', 650.00, 2001, 'Available', 4),
(110, 'SQL Fundamentals', 'John J. Patrick', 400.00, 2012, 'Available', 5),
(111, 'MySQL for beginners', 'Paul DuBois', 700.00, 2013, 'Available', 5),
(112, 'Data Structures', 'Seymour Lipschutz', 550.00, 2013, 'Available', 3),
(113, 'Clean code', 'Robert C. Martin', 750.00, 2015, 'Available', 3),
(115, 'Programmatic Programmer', '	David Thomas', 950.00, 2018, 'Available', 3),
(116, 'AI Prompts', 'James Gogling', 550.00, 2022, 'Available', 3),
(191, 'Python basics', 'Mark Lutz', 850.00, 2020, 'Available', 3);

-- --------------------------------------------------------

--
-- Table structure for table `categories`
--

DROP TABLE IF EXISTS `categories`;
CREATE TABLE `categories` (
  `category_id` int(11) NOT NULL,
  `category_name` varchar(150) DEFAULT NULL,
  `description` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `categories`
--

INSERT INTO `categories` (`category_id`, `category_name`, `description`) VALUES
(1, 'Java', 'Java Programming books'),
(3, 'Python', 'Python Programming Books'),
(4, 'Web Development', 'HTML,CSS,Javascript,React'),
(5, 'Database', 'SQL and mysql query');

-- --------------------------------------------------------

--
-- Table structure for table `issued_books`
--

DROP TABLE IF EXISTS `issued_books`;
CREATE TABLE `issued_books` (
  `issue_id` int(11) NOT NULL,
  `member_id` int(11) DEFAULT NULL,
  `book_id` int(11) DEFAULT NULL,
  `issue_date` date DEFAULT NULL,
  `due_date` date DEFAULT NULL,
  `actual_return_date` date DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `lending`
--

DROP TABLE IF EXISTS `lending`;
CREATE TABLE `lending` (
  `lending_id` int(11) NOT NULL,
  `book_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `member_id` int(11) NOT NULL,
  `issue_date` date NOT NULL,
  `due_date` date NOT NULL,
  `return_date` date DEFAULT NULL,
  `status` varchar(250) NOT NULL DEFAULT 'Borrowed',
  `active_book_id` int(11) GENERATED ALWAYS AS (case when `status` = 'Borrowed' then `book_id` else NULL end) STORED
) ;

--
-- Dumping data for table `lending`
--

INSERT INTO `lending` (`lending_id`, `book_id`, `user_id`, `member_id`, `issue_date`, `due_date`, `return_date`, `status`) VALUES
(1, 116, 1, 1, '2026-09-11', '2026-09-18', '2026-11-12', 'Returned'),
(3, 103, 2, 3, '2026-11-01', '2026-11-15', NULL, 'Borrowed'),
(5, 105, 2, 3, '2026-11-02', '2026-11-16', '2026-11-10', 'Returned'),
(6, 106, 1, 2, '2026-10-01', '2026-11-15', NULL, 'Borrowed'),
(7, 108, 2, 6, '2026-08-01', '2026-08-15', '2026-08-14', 'Returned'),
(8, 105, 2, 3, '2026-11-24', '2026-12-08', '2026-11-24', 'Returned'),
(10, 105, 2, 3, '2026-11-24', '2026-12-08', NULL, 'Borrowed'),
(11, 108, 2, 1, '2026-11-29', '2026-12-13', '2026-11-29', 'Returned'),
(12, 191, 2, 1, '2026-11-30', '2026-12-14', '2026-11-30', 'Returned');

-- --------------------------------------------------------

--
-- Table structure for table `members`
--

DROP TABLE IF EXISTS `members`;
CREATE TABLE `members` (
  `member_id` int(11) NOT NULL,
  `member_name` varchar(150) DEFAULT NULL,
  `email` varchar(150) DEFAULT NULL,
  `phone` varchar(150) DEFAULT NULL,
  `address` varchar(150) DEFAULT NULL,
  `join_date` date DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `members`
--

INSERT INTO `members` (`member_id`, `member_name`, `email`, `phone`, `address`, `join_date`) VALUES
(1, 'Naga', 'nagaguvi@gmail.com', '9812345678', 'No:11, Mouunt road, Puducherry', '2020-02-15'),
(2, 'Meena', 'meenaguvi@gmail.com', '9801234567', 'house no 12, White town, Puducherry', '2020-09-12'),
(3, 'Kuyan', 'kuyanguvi@gmail.com', '8901234567', 'House no 13, SVG Street, Puducherry', '2020-12-12'),
(4, 'Mala', 'malaguvi@gmail.com', '8123456709', 'House no 18, Sanjay ramasamy street', '2021-12-12'),
(5, 'Bala', 'balaguvi@gmail.com', '9012345678', 'House no 5, Ramayana road, chennai', '2021-03-16'),
(6, 'Raju', 'rajuguvi@gmail.com', '7012345678', 'House No 6, Bharat road, Chennai', '2025-09-12'),
(7, 'Kiara', 'kiaraguvi@gmail.com', '9876543210', 'House No 7, Adyar, Chennai', '2021-12-11'),
(8, 'Alia', 'aliaguvi@gmail.com', '9012436587', 'House No 8, Chrompet, Chennai', '2022-01-11'),
(9, 'Karan', 'karanguvi@gmail.com', '9987654321', 'House No 9, Velacherry, Chennai', '2022-03-11'),
(10, 'Keerthi', 'keerthiguvi@gmail.com', '91023435467', 'House No 10, Tidal park, Chennai', '2022-12-11');

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

DROP TABLE IF EXISTS `users`;
CREATE TABLE `users` (
  `user_id` int(11) NOT NULL,
  `user_name` varchar(150) DEFAULT NULL,
  `email` varchar(150) DEFAULT NULL,
  `password` varchar(255) NOT NULL,
  `role` varchar(150) DEFAULT 'Librarian',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`user_id`, `user_name`, `email`, `password`, `role`, `created_at`) VALUES
(1, 'Admin', 'adminguvi@gmail.com', '123456', 'Librarian', '2026-11-11 16:58:34'),
(2, 'librarian', 'librarianguvi@gmail.com', '654321', 'Librarian', '2026-11-11 17:06:42');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `books`
--
ALTER TABLE `books`
  ADD PRIMARY KEY (`book_id`),
  ADD KEY `category_id` (`category_id`);

--
-- Indexes for table `categories`
--
ALTER TABLE `categories`
  ADD PRIMARY KEY (`category_id`);

--
-- Indexes for table `issued_books`
--
ALTER TABLE `issued_books`
  ADD PRIMARY KEY (`issue_id`),
  ADD KEY `member_id` (`member_id`),
  ADD KEY `book_id` (`book_id`);

--
-- Indexes for table `lending`
--
ALTER TABLE `lending`
  ADD PRIMARY KEY (`lending_id`),
  ADD UNIQUE KEY `uq_active_book` (`active_book_id`),
  ADD KEY `fk_lending_book` (`book_id`),
  ADD KEY `fk_lending_member` (`member_id`),
  ADD KEY `fk_lending_user` (`user_id`);

--
-- Indexes for table `members`
--
ALTER TABLE `members`
  ADD PRIMARY KEY (`member_id`),
  ADD UNIQUE KEY `uq_members_email` (`email`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`user_id`),
  ADD UNIQUE KEY `uq_users_email` (`email`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `categories`
--
ALTER TABLE `categories`
  MODIFY `category_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `issued_books`
--
ALTER TABLE `issued_books`
  MODIFY `issue_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `lending`
--
ALTER TABLE `lending`
  MODIFY `lending_id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `members`
--
ALTER TABLE `members`
  MODIFY `member_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `user_id` int(11) NOT NULL AUTO_INCREMENT;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `books`
--
ALTER TABLE `books`
  ADD CONSTRAINT `books_ibfk_1` FOREIGN KEY (`category_id`) REFERENCES `categories` (`category_id`) ON UPDATE CASCADE;

--
-- Constraints for table `issued_books`
--
ALTER TABLE `issued_books`
  ADD CONSTRAINT `issued_books_ibfk_1` FOREIGN KEY (`member_id`) REFERENCES `members` (`member_id`),
  ADD CONSTRAINT `issued_books_ibfk_2` FOREIGN KEY (`book_id`) REFERENCES `books` (`book_id`);

--
-- Constraints for table `lending`
--
ALTER TABLE `lending`
  ADD CONSTRAINT `fk_lending_book` FOREIGN KEY (`book_id`) REFERENCES `books` (`book_id`),
  ADD CONSTRAINT `fk_lending_member` FOREIGN KEY (`member_id`) REFERENCES `members` (`member_id`),
  ADD CONSTRAINT `fk_lending_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
