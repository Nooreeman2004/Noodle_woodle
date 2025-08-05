CREATE DATABASE NoodleWoodle;
USE NoodleWoodle;

-- SECURITY GRANT 
SELECT User, Host FROM mysql.user WHERE User = 'noor' AND Host = 'localhost';
-- CREATE USER 'noor'@'localhost' IDENTIFIED BY '1234';
GRANT SELECT, INSERT, UPDATE, DELETE ON NoodleWoodle.* TO 'noor'@'localhost';

--  SET SQL_SAFE_UPDATES = 0;(UNDO COMMENT TO UNLOCK )
-- tables CREATION
CREATE TABLE Suppliers (
    SupplierID INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(255) NOT NULL,
    ContactInfo VARCHAR(15) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);
ALTER TABLE Suppliers
MODIFY COLUMN ContactInfo VARCHAR(11) NOT NULL; -- 11 digit phone no 

CREATE TABLE Ingredients (
    IngredientID INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(255) NOT NULL,
    Type VARCHAR(255) NOT NULL DEFAULT 'Unknown',
    TypeID INT NOT NULL DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);
-- junction table (many-to-many relationship between Suppliers and Ingredients)
CREATE TABLE SupplierIngredients (
    SupplierID INT,
    IngredientID INT,
    Quantity INT,
    PRIMARY KEY (SupplierID, IngredientID),
    FOREIGN KEY (SupplierID) REFERENCES Suppliers(SupplierID) ON DELETE CASCADE,
    FOREIGN KEY (IngredientID) REFERENCES Ingredients(IngredientID) ON DELETE CASCADE
);
-- changes
ALTER TABLE SupplierIngredients
MODIFY SupplierID INT NOT NULL;
ALTER TABLE SupplierIngredients
MODIFY IngredientID INT NOT NULL;
ALTER TABLE SupplierIngredients
MODIFY Quantity INT NOT NULL;
-- 1-M relationships with Inventory, Dishes, Tables, Employees, Promotions, Events, and Delivery.
CREATE TABLE Restaurants (
    RestaurantID INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(255) NOT NULL,
    Location VARCHAR(255) NOT NULL,
    ContactInfo VARCHAR(11) NOT NULL, 
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

CREATE TABLE Inventory (
    InventoryID INT AUTO_INCREMENT PRIMARY KEY,
    IngredientID INT NOT NULL,
    RestaurantID INT NOT NULL,
    Quantity INT NOT NULL,
    DateReceived TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (IngredientID) REFERENCES Ingredients(IngredientID),
    FOREIGN KEY (RestaurantID) REFERENCES Restaurants(RestaurantID)
);
ALTER TABLE Inventory
ADD CONSTRAINT fk_inventory_ingredient
FOREIGN KEY (IngredientID) REFERENCES Ingredients(IngredientID) ON DELETE CASCADE;

CREATE TABLE Broths (
    BrothID INT AUTO_INCREMENT PRIMARY KEY,
    Type VARCHAR(255) NOT NULL,
    Description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);
CREATE TABLE Customers (
    CustomerID INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(255) NOT NULL,
    Phone VARCHAR(11) NOT NULL, -- 11 digits only
    Email VARCHAR(255) NOT NULL,
    Address VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT valid_email CHECK (Email LIKE '%_@__%.__%')
);
ALTER TABLE Customers
ADD COLUMN Balance DECIMAL(10, 2) DEFAULT 0.00 AFTER Email;

CREATE TABLE Payments (
    PaymentID INT AUTO_INCREMENT PRIMARY KEY,
    CustomerID INT NOT NULL,
    RestaurantID INT NOT NULL,
    PaymentDate DATE NOT NULL,
    Amount DECIMAL(10, 2) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID) ON DELETE CASCADE,
    FOREIGN KEY (RestaurantID) REFERENCES Restaurants(RestaurantID) ON DELETE CASCADE
);

CREATE TABLE Noodles (
    NoodleID INT AUTO_INCREMENT PRIMARY KEY,
    Type VARCHAR(255) NOT NULL,
    Description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

CREATE TABLE Dishes (
    DishID INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(255) NOT NULL,
    Description TEXT,
    Price DECIMAL(10, 2) NOT NULL,
    RestaurantID INT,
    MenuSectionID INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (RestaurantID) REFERENCES Restaurants(RestaurantID),
    FOREIGN KEY (MenuSectionID) REFERENCES MenuSections(MenuSectionID)
);

CREATE TABLE Dish_Ingredients (
    DishID INT,
    IngredientID INT,
    Quantity INT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (DishID, IngredientID),
    FOREIGN KEY (DishID) REFERENCES Dishes(DishID) ON DELETE CASCADE,
    FOREIGN KEY (IngredientID) REFERENCES Ingredients(IngredientID) ON DELETE CASCADE
);

CREATE TABLE LoyaltyPrograms (
    LoyaltyProgramID INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(255) NOT NULL,
    Description TEXT,
    PointsRequired INT NOT NULL,
    Reward VARCHAR(255) NOT NULL,
    DiscountPercentage DECIMAL(5, 2) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

CREATE TABLE Tables (
    TableID INT AUTO_INCREMENT PRIMARY KEY,
    TableNumber INT NOT NULL,
    SeatingCapacity INT NOT NULL,
    RestaurantID INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (RestaurantID) REFERENCES Restaurants(RestaurantID) ON DELETE CASCADE
);

CREATE TABLE Employees (
    EmployeeID INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(255) NOT NULL,
    Role VARCHAR(255) NOT NULL,
    HireDate DATE NOT NULL,
    Salary DECIMAL(10, 2) NOT NULL,
    RestaurantID INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (RestaurantID) REFERENCES Restaurants(RestaurantID) ON DELETE SET NULL
);
ALTER TABLE Employees
ADD ShiftCount INT DEFAULT 0;
CREATE TABLE EmployeeShifts (
    ShiftID INT AUTO_INCREMENT PRIMARY KEY,
    EmployeeID INT NOT NULL,
    ShiftDate DATE NOT NULL,
    StartTime TIME NOT NULL,
    EndTime TIME NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_employee_shift_employee
        FOREIGN KEY (EmployeeID) REFERENCES Employees(EmployeeID)
        ON DELETE CASCADE
);
CREATE TABLE Events (
    EventID INT AUTO_INCREMENT PRIMARY KEY,
    Title VARCHAR(255) NOT NULL,
    Description TEXT,
    EventDate DATE NOT NULL,
    StartTime TIME NOT NULL,
    EndTime TIME NOT NULL,
    Location VARCHAR(255),
    Organizer VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

CREATE TABLE Promotions (
    PromotionID INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(255) NOT NULL,
    Description TEXT,
    DiscountPercentage DECIMAL(5, 2) NOT NULL,
    StartDate DATE NOT NULL,
    EndDate DATE NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

CREATE TABLE Orders (
    OrderID INT AUTO_INCREMENT PRIMARY KEY,
    CustomerID INT,
    RestaurantID INT,
    TableNumber INT,
    OrderDate DATE NOT NULL,
    TotalAmount DECIMAL(10, 2) NOT NULL,
    LoyaltyDiscountApplied DECIMAL(10, 2),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID) ON DELETE SET NULL,
    FOREIGN KEY (RestaurantID) REFERENCES Restaurants(RestaurantID) ON DELETE SET NULL
);
CREATE TABLE Reviews (
    ReviewID INT AUTO_INCREMENT PRIMARY KEY,
    CustomerID INT,
    RestaurantID INT,
    Rating INT NOT NULL,
    Comment TEXT,
    ReviewDate DATE NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID) ON DELETE SET NULL,
    FOREIGN KEY (RestaurantID) REFERENCES Restaurants(RestaurantID) ON DELETE SET NULL
);

CREATE TABLE Complaints (
    ComplaintID INT AUTO_INCREMENT PRIMARY KEY,
    CustomerID INT,
    RestaurantID INT,
    ComplaintDate DATE NOT NULL,
    Details TEXT,
    ResolutionStatus VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID) ON DELETE SET NULL,
    FOREIGN KEY (RestaurantID) REFERENCES Restaurants(RestaurantID) ON DELETE SET NULL
);

CREATE TABLE Reservations (
    ReservationID INT AUTO_INCREMENT PRIMARY KEY,
    CustomerID INT,
    RestaurantID INT,
    ReservationDate DATE NOT NULL,
    NumberOfPeople INT NOT NULL,
    SpecialRequest TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID) ON DELETE CASCADE,
    FOREIGN KEY (RestaurantID) REFERENCES Restaurants(RestaurantID) ON DELETE CASCADE
);

CREATE TABLE OccupiedTables (
    OccupiedTableID INT AUTO_INCREMENT PRIMARY KEY,
    TableID INT,
    ReservationID INT,
    StartTime TIME NOT NULL,
    EndTime TIME NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (TableID) REFERENCES Tables(TableID) ON DELETE CASCADE,
    FOREIGN KEY (ReservationID) REFERENCES Reservations(ReservationID) ON DELETE CASCADE
);

CREATE TABLE Menu (
    DishID INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(255) NOT NULL,
    Category VARCHAR(255),
    Price DECIMAL(10, 2) NOT NULL,
    Description TEXT,
    MenuSectionID INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (MenuSectionID) REFERENCES MenuSections(MenuSectionID)
);

CREATE TABLE Discounts (
    DiscountID INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(255) NOT NULL,
    Description TEXT,
    DiscountPercentage DECIMAL(5, 2) NOT NULL,
    StartDate DATE NOT NULL,
    EndDate DATE NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

CREATE TABLE Delivery (
    DeliveryID INT AUTO_INCREMENT PRIMARY KEY,
    OrderID INT,
    DeliveryDate DATE NOT NULL,
    DeliveryTime TIME NOT NULL,
    DeliveryAddress VARCHAR(255) NOT NULL,
    DeliveryStatus VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID) ON DELETE CASCADE
);
CREATE TABLE OrderItems (
    OrderItemID INT AUTO_INCREMENT PRIMARY KEY,
    OrderID INT NOT NULL,
    DishID INT NOT NULL,
    Quantity INT NOT NULL,
    Price DECIMAL(10, 2) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID) ON DELETE CASCADE,
    FOREIGN KEY (DishID) REFERENCES Dishes(DishID) ON DELETE CASCADE
);

DELIMITER //

CREATE PROCEDURE AddRatingColumnIfNeeded()
BEGIN
    DECLARE columnCount INT;

    -- Check if the Rating column exists
    SELECT COUNT(*)
    INTO columnCount
    FROM information_schema.columns
    WHERE table_name = 'Reviews'
    AND column_name = 'Rating';

    -- If the column does not exist, add it
    IF columnCount = 0 THEN
        ALTER TABLE Reviews
        ADD Rating DECIMAL(2, 1) NOT NULL,
        ADD Response TEXT;
    END IF;
END //

DELIMITER ;

CALL AddRatingColumnIfNeeded();

DROP PROCEDURE IF EXISTS AddRatingColumnIfNeeded;

CREATE TABLE Waitlist (
    WaitlistID INT AUTO_INCREMENT PRIMARY KEY,
    CustomerID INT,
    RestaurantID INT,
    WaitlistDate DATE NOT NULL,
    NumberOfPeople INT NOT NULL,
    SpecialRequest TEXT,
    WaitlistStatus VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID) ON DELETE CASCADE,
    FOREIGN KEY (RestaurantID) REFERENCES Restaurants(RestaurantID) ON DELETE CASCADE
);

CREATE TABLE IngredientTypes (
    TypeID INT AUTO_INCREMENT PRIMARY KEY,
    TypeName VARCHAR(255) NOT NULL
);



-- Customers
INSERT INTO Customers (Name, Phone, Email, Address) VALUES
('Jawad Khan', '1234567890', 'jawad.khan@example.com', '123 Main St'),
('Noor', '0987654321', 'noor@example.com', '456 Elm St'),
('Ayesha', '5678901234', 'ayesha@example.com', '789 Maple St'),
('Omar', '3456789012', 'omar@example.com', '101 Oak St'),
('Fatima', '6789012345', 'fatima@example.com', '202 Pine St'),
('Ahmed', '7890123456', 'ahmed@example.com', '303 Cedar St'),
('Sara', '8901234567', 'sara@example.com', '404 Birch St'),
('Zain', '9012345678', 'zain@example.com', '505 Walnut St'),
('Ali', '1234567891', 'ali@example.com', '606 Ash St'),
('Lina', '2345678901', 'lina@example.com', '707 Cherry St');

-- Restaurants
INSERT INTO Restaurants (Name, Location, ContactInfo) VALUES
('Restaurant A', '123 Main St', '123-456-7890'),
('Restaurant B', '456 Elm St', '098-765-4321'),
('Restaurant C', '789 Maple St', '234-567-8901'),
('Restaurant D', '101 Oak St', '345-678-9012'),
('Restaurant E', '202 Pine St', '456-789-0123'),
('Restaurant F', '303 Cedar St', '567-890-1234'),
('Restaurant G', '404 Birch St', '678-901-2345'),
('Restaurant H', '505 Walnut St', '789-012-3456'),
('Restaurant I', '606 Ash St', '890-123-4567'),
('Restaurant J', '707 Cherry St', '901-234-5678');

-- MenuSections
INSERT INTO MenuSections (Name, Description) VALUES
('Appetizers', 'Start your meal with these delicious bites'),
('Main Courses', 'Hearty main dishes to satisfy your hunger'),
('Desserts', 'Sweet treats to end your meal'),
('Beverages', 'Refreshments to complement your meal'),
('Salads', 'Fresh and healthy salads'),
('Soups', 'Warm and comforting soups'),
('Sides', 'Perfect side dishes'),
('Breakfast', 'Start your day with a hearty breakfast'),
('Lunch', 'Delicious midday meals'),
('Dinner', 'Satisfying evening meals');
INSERT INTO EmployeeShifts (EmployeeID, ShiftDate, StartTime, EndTime)
VALUES
    (1, '2024-06-01', '09:00:00', '17:00:00'),
    (2, '2024-06-01', '12:00:00', '20:00:00'),
    (3, '2024-06-01', '16:00:00', '23:00:00'),
    (1, '2024-06-02', '09:00:00', '17:00:00'),
    (2, '2024-06-02', '12:00:00', '20:00:00'),
    (3, '2024-06-02', '16:00:00', '23:00:00');


-- Broths
INSERT INTO Broths (Type, Description) VALUES
('Chicken', 'A flavorful chicken broth'),
('Vegetable', 'A light and refreshing vegetable broth'),
('Beef', 'Rich and hearty beef broth'),
('Miso', 'Traditional Japanese miso broth'),
('Seafood', 'A rich broth made from seafood'),
('Pork', 'Savory pork broth'),
('Tomato', 'Tangy and flavorful tomato broth'),
('Mushroom', 'Earthy and rich mushroom broth'),
('Spicy', 'A hot and spicy broth'),
('Herbal', 'A soothing herbal broth');

-- LoyaltyPrograms
INSERT INTO LoyaltyPrograms (Name, Description, PointsRequired, Reward, DiscountPercentage)
VALUES
('Bronze Loyalty', 'Basic loyalty program', 100, 'Discount on next purchase', 5.00),
('Silver Loyalty', 'Intermediate loyalty program', 200, 'Discount on next purchase', 10.00),
('Gold Loyalty', 'Advanced loyalty program', 300, 'Free meal', 15.00),
('Platinum Loyalty', 'Premium loyalty program', 400, 'Exclusive discount', 20.00),
('Diamond Loyalty', 'Top-tier loyalty program', 500, 'Free meal for two', 25.00),
('Ruby Loyalty', 'Special loyalty program', 600, 'Gift voucher', 30.00),
('Sapphire Loyalty', 'Elite loyalty program', 700, 'Exclusive event access', 35.00),
('Emerald Loyalty', 'Luxury loyalty program', 800, 'Complimentary dessert', 40.00),
('Topaz Loyalty', 'VIP loyalty program', 900, 'Priority seating', 45.00);
INSERT INTO Menu (Name, Category, Price, Description, MenuSectionID)
VALUES
    ('Spaghetti Bolognese', 'Pasta', 12.99, 'Spaghetti pasta with beef Bolognese sauce', 1),
    ('Margherita Pizza', 'Pizza', 10.99, 'Classic pizza with tomato sauce, mozzarella, and basil', 1),
    ('Caesar Salad', 'Salad', 8.99, 'Romaine lettuce, croutons, Parmesan cheese, and Caesar dressing', 2),
    ('Chicken Alfredo', 'Pasta', 14.99, 'Fettuccine pasta with creamy Alfredo sauce and grilled chicken', 1),
    ('Beef Burger', 'Burger', 9.99, 'Grilled beef patty with lettuce, tomato, onion, and pickles on a bun', 3),
    ('Fish and Chips', 'Seafood', 11.99, 'Deep-fried fish fillets served with French fries and tartar sauce', 3),
    ('Chicken Tikka Masala', 'Indian', 13.99, 'Grilled chicken in a creamy tomato sauce with Indian spices', 4),
    ('Vegetable Stir-Fry', 'Asian', 10.99, 'Mixed vegetables stir-fried in a savory sauce, served with rice', 2),
    ('Cheesecake', 'Dessert', 6.99, 'Creamy cheesecake with a graham cracker crust, topped with fruit compote', 5),
    ('Chocolate Brownie', 'Dessert', 5.99, 'Rich chocolate brownie served warm with vanilla ice cream', 5);


-- Noodles
INSERT INTO Noodles (Type, Description) VALUES
('Ramen', 'Traditional Japanese ramen noodles'),
('Udon', 'Thick and chewy Japanese udon noodles'),
('Soba', 'Buckwheat noodles from Japan'),
('Glass', 'Transparent noodles made from mung beans'),
('Egg', 'Classic egg noodles'),
('Rice', 'Versatile rice noodles');

-- Reviews (continued)
INSERT INTO Reviews (CustomerID, RestaurantID, Rating, Comment, ReviewDate) VALUES
(3, 3, 4, 'Nice ambiance and tasty food', '2024-06-03'),
(4, 4, 3, 'Good value for money', '2024-06-04'),
(5, 5, 5, 'Love their fries!', '2024-06-05'),
(6, 6, 4, 'Quick service and good portions', '2024-06-06'),
(7, 7, 3, 'Decent food, but could be better', '2024-06-07'),
(8, 8, 5, 'Amazing dessert!', '2024-06-08'),
(9, 9, 4, 'Great selection of dishes', '2024-06-09'),
(10, 10, 5, 'Excellent service', '2024-06-10');

INSERT INTO Employees (Name, Role, HireDate, Salary, RestaurantID)
VALUES
  ('John Doe', 'Chef', '2024-05-29', 50000.00, 1),
  ('Jane Smith', 'Waiter', '2024-05-29', 30000.00, 2),
  ('David Brown', 'Manager', '2024-05-29', 70000.00, 3),
  ('Sarah Johnson', 'Chef', '2024-05-29', 55000.00, 4),
  ('Michael Lee', 'Waiter', '2024-05-29', 32000.00, 5),
  ('Emily Davis', 'Manager', '2024-05-29', 72000.00, 6),
  ('James Wilson', 'Chef', '2024-05-29', 52000.00, 7),
  ('Emma Moore', 'Waiter', '2024-05-29', 31000.00, 8),
  ('Daniel Taylor', 'Manager', '2024-05-29', 70000.00, 9),
  ('Olivia Anderson', 'Chef', '2024-05-29', 53000.00, 10);
INSERT INTO Suppliers (Name, ContactInfo)
VALUES
('Supplier1', '12345678901'),
('Supplier2', '98765432102'),
('Supplier3', '55555555503'),
('Supplier4', '11111111104'),
('Supplier5', '22222222205'),
('Supplier6', '33333333306'),
('Supplier7', '44444444407'),
('Supplier8', '66666666608'),
('Supplier9', '77777777709'),
('Supplier10', '88888888810');

-- Tables
INSERT INTO Tables (TableNumber, SeatingCapacity, RestaurantID) VALUES
 (1, 4, 1),
 (2, 2, 1),
 (3, 6, 2),
 (4, 4, 2),
 (5, 8, 3),
 (6, 6, 3),
 (7, 4, 4),
 (8, 2, 4),
 (9, 6, 5),
 (10, 4, 5),
 (11, 8, 6),
 (12, 6, 6),
 (13, 4, 7),
 (14, 2, 7),
 (15, 6, 8),
 (16, 4, 8),
 (17, 8, 9),
 (18, 6, 9),
 (19, 4, 10),
 (20, 2, 10);


-- Reservations
INSERT INTO Reservations (CustomerID, RestaurantID, ReservationDate, NumberOfPeople, SpecialRequest)
VALUES
  (1, 1, '2024-06-15', 4, 'Window seat preferred'),
  (2, 2, '2024-06-16', 2, NULL),
  (3, 3, '2024-06-17', 6, 'Allergic to peanuts'),
  (4, 4, '2024-06-18', 4, NULL),
  (5, 5, '2024-06-19', 8, 'Birthday celebration'),
  (6, 6, '2024-06-20', 6, NULL),
  (7, 7, '2024-06-21', 4, NULL),
  (8, 8, '2024-06-22', 2, 'Vegetarian'),
  (9, 9, '2024-06-23', 6, 'Anniversary dinner'),
  (10, 10, '2024-06-24', 4, NULL);



-- Payments
INSERT INTO Payments (CustomerID, RestaurantID, PaymentDate, Amount) VALUES
(1, 1, '2024-06-15', 50.00),
(2, 2, '2024-06-16', 40.00),
(3, 3, '2024-06-17', 60.00),
(4, 4, '2024-06-18', 45.00),
(5, 5, '2024-06-19', 55.00),
(6, 6, '2024-06-20', 70.00),
(7, 7, '2024-06-21', 30.00),
(8, 8, '2024-06-22', 25.00),
(9, 9, '2024-06-23', 65.00),
(10, 10, '2024-06-24', 40.00);

-- Orders
INSERT INTO Orders (CustomerID, RestaurantID, TableNumber, OrderDate, TotalAmount) VALUES
 (1, 1, 1, '2024-06-15', 50.00),
 (2, 2, 3, '2024-06-16', 40.00),
 (3, 3, 5, '2024-06-17', 60.00),
 (4, 4, 7, '2024-06-18', 45.00),
 (5, 5, 9, '2024-06-19', 55.00),
 (6, 6, 11, '2024-06-20', 70.00),
 (7, 7, 13, '2024-06-21', 30.00),
 (8, 8, 15, '2024-06-22', 25.00),
 (9, 9, 17, '2024-06-23', 65.00),
 (10, 10, 19, '2024-06-24', 40.00);


INSERT INTO Dishes (Name, Description, Price, RestaurantID, MenuSectionID)
VALUES
('Chicken Noodle Soup', 'A classic comfort food dish made with chicken, noodles, and vegetables.', 12.99, 1, 1),
('Beef Broth', 'A hearty and flavorful broth made with beef and vegetables.', 9.99, 2, 2),
('Vegetable Stir Fry', 'A colorful and nutritious stir-fry made with a variety of vegetables and your choice of protein.', 14.99, 3, 3),
('Spaghetti Bolognese', 'A classic Italian dish made with spaghetti, ground beef, and tomato sauce.', 15.99, 1, 1),
('Chicken Fajitas', 'A spicy and flavorful dish made with chicken, peppers, onions, and tortillas.', 16.99, 2, 2),
('Fish and Chips', 'A classic British dish made with battered and fried fish, served with fries.', 13.99, 3, 3),
('Chicken Tikka Masala', 'A popular Indian-inspired dish made with marinated chicken, creamy tomato sauce, and basmati rice.', 17.99, 1, 1),
('Beef and Mushroom Gravy', 'A hearty and savory dish made with beef, mushrooms, and a rich gravy.', 14.99, 2, 2),
('Vegetable Curry', 'A flavorful and nutritious curry made with a variety of vegetables and your choice of protein.', 15.99, 3, 3),
('Chicken Quesadilla', 'A spicy and satisfying dish made with chicken, cheese, and tortillas.', 16.99, 1, 2);
INSERT INTO Ingredients (Name, Type, TypeID) VALUES
('Tomato', 'Vegetable', 1),
('Lettuce', 'Vegetable', 1),
('Cheese', 'Dairy', 2),
('Chicken', 'Meat', 3),
('Beef', 'Meat', 3),
('Pork', 'Meat', 3),
('Rice', 'Grain', 4),
('Pasta', 'Grain', 4),
('Bread', 'Grain', 4),
('Onion', 'Vegetable', 1),
('Pepper', 'Vegetable', 1),
('Carrot', 'Vegetable', 1),
('Fish', 'Seafood', 5),
('Shrimp', 'Seafood', 5),
('Egg', 'Dairy', 2),
('Milk', 'Dairy', 2),
('Butter', 'Dairy', 2),
('Flour', 'Grain', 4),
('Sugar', 'Sweetener', 6),
('Salt', 'Seasoning', 7),
('Pepperoni', 'Meat', 3),
('Mushroom', 'Vegetable', 1),
('Soy Sauce', 'Condiment', 8),
('Garlic', 'Vegetable', 1),
('Olive Oil', 'Oil', 9),
('Vinegar', 'Condiment', 8),
('Lemon', 'Fruit', 10),
('Honey', 'Sweetener', 6),
('Mustard', 'Condiment', 8),
('Ketchup', 'Condiment', 8);

-- Inventory
INSERT INTO Inventory (IngredientID, RestaurantID, Quantity, DateReceived) VALUES
 (1, 1, 100, '2024-05-29'),
 (2, 1, 200, '2024-05-29'),
 (3, 1, 150, '2024-05-29'),
 (4, 2, 120, '2024-05-29'),
 (5, 2, 180, '2024-05-29'),
 (6, 2, 100, '2024-05-29'),
 (7, 3, 80, '2024-05-29'),
 (8, 3, 150, '2024-05-29'),
 (9, 3, 200, '2024-05-29'),
 (10, 4, 100, '2024-05-29'),
 (11, 4, 180, '2024-05-29'),
 (12, 4, 150, '2024-05-29'),
 (13, 5, 120, '2024-05-29'),
 (14, 5, 200, '2024-05-29'),
 (15, 5, 100, '2024-05-29'),
 (16, 6, 80, '2024-05-29'),
 (17, 6, 150, '2024-05-29'),
 (18, 6, 200, '2024-05-29'),
 (19, 7, 100, '2024-05-29'),
 (20, 7, 180, '2024-05-29'),
 (21, 7, 150, '2024-05-29'),
 (22, 8, 120, '2024-05-29'),
 (23, 8, 200, '2024-05-29'),
 (24, 8, 100, '2024-05-29'),
 (25, 9, 80, '2024-05-29'),
 (26, 9, 150, '2024-05-29'),
 (27, 9, 200, '2024-05-29'),
 (28, 10, 100, '2024-05-29'),
 (29, 10, 180, '2024-05-29'),
 (30, 10, 150, '2024-05-29');
 INSERT INTO SupplierIngredients (SupplierID, IngredientID, Quantity) VALUES
(1, 1, 100),  -- Supplier 1 supplies Ingredient 1 with quantity 100
(2, 2, 200),  -- Supplier 2 supplies Ingredient 2 with quantity 200
(3, 3, 300);  -- Supplier 3 supplies Ingredient 3 with quantity 300
COMMIT;

-- CREATING A RESERVATION (USING TRANSACTIONS)
START TRANSACTION; 
INSERT INTO Reservations (CustomerID, RestaurantID, ReservationDate, NumberOfPeople, SpecialRequest)
VALUES (1, 1, '2024-06-01', 4, 'Window seat');
SET @reservation_id = LAST_INSERT_ID(); 
INSERT INTO OccupiedTables (TableID, ReservationID, StartTime, EndTime)
VALUES (1, @reservation_id, '18:00:00', '20:00:00');
COMMIT; 

-- PLACING AN ORDER 
START TRANSACTION; 
INSERT INTO Orders (CustomerID, RestaurantID, TableNumber, OrderDate, TotalAmount, LoyaltyDiscountApplied)
VALUES (1, 1, 1, '2024-06-01', 50.00, 5.00);
SET @order_id = LAST_INSERT_ID(); 
INSERT INTO OrderItems (OrderID, DishID, Quantity, Price)
VALUES
(1, 3, 2, 10.00),
(1, 4, 1, 15.00);


-- managing employee shifts
START TRANSACTION;
INSERT INTO EmployeeShifts (EmployeeID, ShiftDate, StartTime, EndTime)
VALUES (1, '2024-06-01', '09:00:00', '17:00:00');
UPDATE Employees
SET ShiftCount = ShiftCount + 1
WHERE EmployeeID = 1;
COMMIT;

-- inventory update transaction
START TRANSACTION;
UPDATE Inventory
SET Quantity = Quantity - 1
WHERE IngredientID = @ingredient_id;
COMMIT;

-- Employee Shift Count Transaction:
START TRANSACTION;
UPDATE Employees
SET ShiftCount = ShiftCount + 1
WHERE EmployeeID = 1;
COMMIT;



-
-- functions
-- displays the last_name, job_id, hire_date, and employee_id for each  employee
SELECT EmployeeID AS employee_id, Name AS last_name, Role AS job_id, HireDate AS STARTDATE
FROM Employees;
 -- employees and name the columns as Employee and Title
SELECT CONCAT(Name, ', ', Role) AS Employee, Role AS Title
FROM Employees;

-- -- Select first_name and calculate annual salary
SELECT Name AS first_name, 
       Salary * 12 AS annual_salary
FROM Employees;


--  Select the last name and calculate the number of months worked
SELECT Name AS last_name,
       CEIL(DATEDIFF(CURDATE(), HireDate) / 30) AS MONTHS_WORKED
FROM Employees
ORDER BY MONTHS_WORKED;

-- Select the job title and count the number of people with the same job
SELECT Role AS job_title, COUNT(*) AS number_of_people
FROM Employees
GROUP BY Role;


-- Selecting dish names and prices for a specific restaurant
SELECT d.Name AS Dish_Name, d.Price
FROM Dishes d
WHERE d.RestaurantID = 1; -- Specify the restaurant ID

-- Calculating total earnings for a specific restaurant
SELECT SUM(o.TotalAmount) AS Total_Earnings
FROM Orders o
WHERE o.RestaurantID = 1; -- Specify the restaurant ID

-- Selecting ingredients and quantities for a specific dish
SELECT i.Name AS Ingredient_Name, di.Quantity
FROM Dish_Ingredients di
JOIN Ingredients i ON di.IngredientID = i.IngredientID
WHERE di.DishID = 5; 

-- Counting total reservations for a specific restaurant
SELECT COUNT(ReservationID) AS Total_Reservations
FROM Reservations
WHERE RestaurantID = 1; -- Specify the restaurant ID



-- updating  inventory
UPDATE Inventory
SET Quantity = Quantity + 10
WHERE RestaurantID = 1
AND IngredientID = 1;

INSERT INTO Events (Title, Description, EventDate, StartTime, EndTime, Location, Organizer)
VALUES ('Summer Festival', 'Join us for a day of music, food, and fun!', '2024-07-15', '10:00:00', '18:00:00', 'City Park', 'Local Community Committee');

-- creating promotion deal
-- Inserting sample data into Promotions table
INSERT INTO Promotions (Name, Description, DiscountPercentage, StartDate, EndDate)
VALUES
('Summer Special', 'Get a discount on all summer menu items!', 15.00, '2024-06-01', '2024-08-31'),
('Weekend Delight', 'Enjoy a special weekend discount!', 10.00, '2024-05-31', '2024-06-30'),
('Loyalty Bonus', 'Special discount for loyalty program members.', 20.00, '2024-06-01', '2024-12-31'),
('Holiday Feast', 'Festive discounts on holiday season menu.', 25.00, '2024-12-01', '2024-12-31'),
('New Year Bash', 'Celebrate the new year with amazing discounts!', 30.00, '2024-12-31', '2025-01-01');

-- updating an event
UPDATE Events
SET Location = 'City Center'
WHERE EventID = 1; -- Assuming the event ID is 1
 
 -- events on specific date
 SELECT * FROM Events
WHERE EventDate = '2024-07-15';
 -- organizer 
 SELECT * FROM Events
WHERE Organizer = 'Local Community Committee';

-- update an employeee detail
UPDATE EmployeeShifts
SET StartTime = '10:00:00'
WHERE ShiftID = 1; -- Assuming ShiftID is 1

 -- Selecting Employee Shifts by Date
 SELECT * FROM EmployeeShifts
WHERE ShiftDate = '2024-06-01';

 -- update a customer detail
 UPDATE Customers
SET Phone = '9876543210'
WHERE CustomerID = 1; 

-- updating a dish price
UPDATE Dishes
SET Price = 10.99
WHERE DishID = 1; -- Assuming DishID is 1


-- UpdateInventoryQuantity Procedure
 DELIMITER //

CREATE PROCEDURE UpdateInventoryQuantity(
    IN ingredientID INT,
    IN newQuantity INT
)
BEGIN
    UPDATE Inventory
    SET Quantity = newQuantity
    WHERE IngredientID = ingredientID;
END //

DELIMITER ;
CALL UpdateInventoryQuantity(1, 100); -- Replace 1 with the desired ingredientID and 100 with the new quantity

-- AddIngredientType Procedure:
DELIMITER //

CREATE PROCEDURE AddIngredientType(
    IN typeName VARCHAR(255)
)
BEGIN
    INSERT INTO IngredientTypes (TypeName) VALUES (typeName);
END //

DELIMITER ;
CALL AddIngredientType('BUFFET');


-- GetTotalOrders Procedure
DELIMITER //

CREATE PROCEDURE GetTotalOrders(
    IN restaurantID INT
)
BEGIN
    SELECT COUNT(*) AS TotalOrders
    FROM Orders
    WHERE RestaurantID = restaurantID;
END //

DELIMITER ;
CALL GetTotalOrders(4); -- Replace 1 with the desired restaurantID

-- GetCustomerReviews
DELIMITER //

CREATE PROCEDURE GetCustomerReviews(
    IN customerID INT
)
BEGIN
    SELECT *
    FROM Reviews
    WHERE CustomerID = customerID;
END //

DELIMITER ;
CALL GetCustomerReviews(1); -- Replace 1 with the desired customerID


-- GetMenuItems Procedure:

DELIMITER //

CREATE PROCEDURE GetMenuItems(
    IN menuSectionID INT
)
BEGIN
    SELECT *
    FROM Dishes
    WHERE MenuSectionID = menuSectionID;
END //
DELIMITER ;
CALL GetMenuItems(1); -- Replace 1 with the desired menuSectionID


-- UpdateDishPrice Procedure:
DELIMITER //
CREATE PROCEDURE UpdateDishPrice(
    IN dishID INT,
    IN newPrice DECIMAL(10, 2)
)
BEGIN
    UPDATE Dishes
    SET Price = newPrice
    WHERE DishID = dishID;
END //
DELIMITER ;
CALL UpdateDishPrice(1, 15.99);


-- ViewMenu
CREATE VIEW ViewMenuWithSections AS
SELECT 
    m.DishID,
    m.Name AS DishName,
    m.Category,
    m.Price,
    m.Description AS DishDescription,
    ms.Name AS MenuSectionName
FROM Menu m
JOIN MenuSections ms ON m.MenuSectionID = ms.MenuSectionID;
SELECT * FROM ViewMenuWithSections;

-- ViewAvailableTables
CREATE VIEW ViewAvailableTables AS
SELECT t.TableNumber
FROM Tables t
LEFT JOIN OccupiedTables ot ON t.TableID = ot.TableID
WHERE ot.TableID IS NULL; -- left join
SELECT * FROM ViewAvailableTables;

-- ViewEmployeeSchedule
CREATE VIEW ViewEmployeeSchedule AS
SELECT es.EmployeeID, es.ShiftDate AS schedule_date, es.StartTime AS start_time, es.EndTime AS end_time
FROM EmployeeShifts es;
select * from ViewEmployeeSchedule;

-- promotions
CREATE VIEW ViewPromotions AS
SELECT p.PromotionID, p.Name AS PromotionName, p.Description, p.DiscountPercentage, p.StartDate, p.EndDate
FROM Promotions p;
select * from ViewPromotions;

-- reivews  
CREATE VIEW ViewCustomerReviews AS
SELECT r.ReviewID, c.Name AS CustomerName, r.ReviewDate, r.Rating, r.Comment
FROM Reviews r
JOIN Customers c ON r.CustomerID = c.CustomerID;
select * from ViewCustomerReviews;
 
 
 -- indexes
 CREATE INDEX idx_customers_email ON Customers (Email);
CREATE INDEX idx_customers_phone ON Customers (Phone);
CREATE INDEX idx_orders_customer_id ON Orders (CustomerID);
CREATE INDEX idx_orders_restaurant_id ON Orders (RestaurantID);

CREATE INDEX idx_inventory_ingredient_id ON Inventory (IngredientID);

-- With Index Call
CREATE INDEX idx_customers_email ON Customers (Email);
SELECT * FROM Customers WHERE Email = 'ali@example.com';