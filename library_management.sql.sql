-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Nov 12, 2026 at 07:34 PM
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

-- --------------------------------------------------------

--
-- Table structure for table `books`
--

CREATE TABLE `books` (
  `book_id` int(8) NOT NULL,
  `title` varchar(150) NOT NULL,
  `author` varchar(150) NOT NULL,
  `price` decimal(10,2) NOT NULL,
  `published_year` int(150) NOT NULL,
  `availability` varchar(200) NOT NULL,
  `category_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `books`
--

INSERT INTO `books` (`book_id`, `title`, `author`, `price`, `published_year`, `availability`, `category_id`) VALUES
(103, 'Javascript guide', 'David Flanagan', 800.00, 2008, 'Not Available', 4),
(105, 'React Basics', 'John Smith', 500.00, 2010, 'Available', 4),
(106, 'Java', 'James Gosling', 450.00, 2005, 'Not available', 1),
(108, 'HTML & CSS', 'Jon Duckett', 650.00, 2001, 'Available', 4),
(110, 'SQL Fundamentals', 'John J. Patrick', 400.00, 2012, 'Not Available', 5),
(111, 'MySQL for beginners', 'Paul DuBois', 700.00, 2013, 'Available', 5),
(112, 'Data Structures', 'Seymour Lipschutz', 550.00, 2013, 'Not Available', 3),
(113, 'Clean code', 'Robert C. Martin', 750.00, 2015, 'Available', 3),
(115, 'Programmatic Programmer', '	David Thomas', 950.00, 2018, 'Not Available', 3),
(116, 'AI Prompts', 'James Gogling', 550.00, 2022, 'Available', 3),
(191, 'Python basics', 'Mark Lutz', 850.00, 2020, 'Available', 3);

-- --------------------------------------------------------

--
-- Table structure for table `categories`
--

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
-- Table structure for table `lending`
--

CREATE TABLE `lending` (
  `lending_id` int(11) NOT NULL,
  `book_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `member_id` int(11) NOT NULL,
  `issue_date` date NOT NULL,
  `due_date` date NOT NULL,
  `return_date` date DEFAULT NULL,
  `status` varchar(250) NOT NULL DEFAULT 'Borrowed'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `lending`
--

INSERT INTO `lending` (`lending_id`, `book_id`, `user_id`, `member_id`, `issue_date`, `due_date`, `return_date`, `status`) VALUES
(1, 116, 1, 1, '2026-09-11', '2026-09-18', '2026-11-12', 'Returned'),
(3, 103, 2, 3, '2026-11-01', '2026-11-15', '0000-00-00', 'Borrowed'),
(4, 103, 2, 3, '2026-11-01', '2026-11-15', '0000-00-00', 'Borrowed'),
(5, 105, 2, 3, '2026-11-02', '2026-11-16', '2026-11-10', 'Returned'),
(6, 106, 1, 2, '2026-10-01', '2026-11-15', '0000-00-00', 'Borrowed'),
(7, 108, 2, 6, '2026-08-01', '2026-08-15', '2026-08-14', 'Returned');

-- --------------------------------------------------------

--
-- Table structure for table `members`
--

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

CREATE TABLE `users` (
  `user_id` int(11) NOT NULL,
  `user_name` varchar(150) DEFAULT NULL,
  `email` varchar(150) DEFAULT NULL,
  `password` varchar(150) DEFAULT NULL,
  `role` varchar(150) DEFAULT 'Libarian',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`user_id`, `user_name`, `email`, `password`, `role`, `created_at`) VALUES
(1, 'Admin', 'adminguvi@gmail.com', '123456', 'Librarian', '2026-11-11 16:58:34'),
(2, 'librarian', 'librarianguvi@gmail.com', '654321', 'Libarian', '2026-11-11 17:06:42');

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
-- Indexes for table `lending`
--
ALTER TABLE `lending`
  ADD PRIMARY KEY (`lending_id`),
  ADD KEY `fk_lending_book` (`book_id`),
  ADD KEY `fk_lending_member` (`member_id`),
  ADD KEY `fk_lending_user` (`user_id`);

--
-- Indexes for table `members`
--
ALTER TABLE `members`
  ADD PRIMARY KEY (`member_id`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`user_id`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `categories`
--
ALTER TABLE `categories`
  MODIFY `category_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `lending`
--
ALTER TABLE `lending`
  MODIFY `lending_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT for table `members`
--
ALTER TABLE `members`
  MODIFY `member_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `user_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `books`
--
ALTER TABLE `books`
  ADD CONSTRAINT `books_ibfk_1` FOREIGN KEY (`category_id`) REFERENCES `categories` (`category_id`) ON UPDATE CASCADE;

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
