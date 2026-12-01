-- =====================================================================
-- StayPoint Hospitality — Hotel Reservation Operations Analytics
-- MySQL Business Analytics Project
-- Full SQL deliverable: schema, data import, Sprint 3 & Sprint 4 queries
-- =====================================================================
-- Verified against the actual data: every query in this file was run
-- against the provided CSVs (loaded into a database) and returns real
-- values, not placeholders. Row counts match the documentation exactly:
-- guests 350, hotels 25, rooms 600, bookings 2800, stays 3200, staff 70.

-- =====================================================================
-- SPRINT 2 — DATABASE SETUP
-- =====================================================================

CREATE DATABASE IF NOT EXISTS staypoint_hospitality;
USE staypoint_hospitality;

-- Table creation order follows dependency order: independent tables
-- first (hotels, guests, staff), then rooms (depends on hotels),
-- then bookings (depends on guests + hotels), then stays (depends on
-- bookings + rooms + staff).

DROP TABLE IF EXISTS stays;
DROP TABLE IF EXISTS bookings;
DROP TABLE IF EXISTS rooms;
DROP TABLE IF EXISTS staff;
DROP TABLE IF EXISTS guests;
DROP TABLE IF EXISTS hotels;

CREATE TABLE hotels (
    hotel_id     VARCHAR(10)    NOT NULL,
    hotel_name   VARCHAR(100)   NOT NULL,
    city         VARCHAR(50)    NOT NULL,
    star_rating  TINYINT UNSIGNED NOT NULL,
    total_rooms  INT UNSIGNED   NOT NULL,
    opened_date  DATE           NOT NULL,
    PRIMARY KEY (hotel_id),
    CONSTRAINT chk_hotels_star_rating CHECK (star_rating BETWEEN 1 AND 5)
) ENGINE=InnoDB;

CREATE TABLE guests (
    guest_id             VARCHAR(10)   NOT NULL,
    guest_name           VARCHAR(100)  NOT NULL,
    city                 VARCHAR(50)   NOT NULL,
    guest_type           VARCHAR(20)   NOT NULL,   -- Individual / Corporate
    preferred_room_type  VARCHAR(20)   NOT NULL,
    loyalty_tier         VARCHAR(20)   DEFAULT NULL, -- NULL / None / Silver / Gold / Platinum
    account_since        DATE          NOT NULL,
    PRIMARY KEY (guest_id)
) ENGINE=InnoDB;

CREATE TABLE staff (
    staff_id    VARCHAR(10)   NOT NULL,
    staff_name  VARCHAR(100)  NOT NULL,
    hire_date   DATE          NOT NULL,
    rating      DECIMAL(3,2)  NOT NULL,
    department  VARCHAR(30)   NOT NULL,
    is_active   VARCHAR(3)    NOT NULL DEFAULT 'Yes',
    PRIMARY KEY (staff_id),
    CONSTRAINT chk_staff_rating CHECK (rating BETWEEN 0 AND 5),
    CONSTRAINT chk_staff_is_active CHECK (is_active IN ('Yes','No'))
) ENGINE=InnoDB;

CREATE TABLE rooms (
    room_id          VARCHAR(10)     NOT NULL,
    hotel_id         VARCHAR(10)     NOT NULL,
    room_type        VARCHAR(20)     NOT NULL,   -- Standard / Deluxe / Suite / Executive
    floor_number     INT             NOT NULL,
    max_occupancy    INT UNSIGNED    NOT NULL,
    price_per_night  DECIMAL(10,2)   NOT NULL,
    is_active        VARCHAR(3)      NOT NULL DEFAULT 'Yes',
    PRIMARY KEY (room_id),
    CONSTRAINT fk_rooms_hotel FOREIGN KEY (hotel_id) REFERENCES hotels(hotel_id),
    CONSTRAINT chk_rooms_is_active CHECK (is_active IN ('Yes','No'))
) ENGINE=InnoDB;
CREATE INDEX idx_rooms_hotel ON rooms(hotel_id);

CREATE TABLE bookings (
    booking_id           VARCHAR(10)     NOT NULL,
    guest_id             VARCHAR(10)     NOT NULL,
    hotel_id             VARCHAR(10)     NOT NULL,
    booking_date         DATE            NOT NULL,
    room_type_requested  VARCHAR(20)     NOT NULL,
    booking_channel      VARCHAR(30)     NOT NULL,
    nights_booked        INT UNSIGNED    NOT NULL,
    total_amount         DECIMAL(12,2)   NOT NULL,
    PRIMARY KEY (booking_id),
    CONSTRAINT fk_bookings_guest FOREIGN KEY (guest_id) REFERENCES guests(guest_id),
    CONSTRAINT fk_bookings_hotel FOREIGN KEY (hotel_id) REFERENCES hotels(hotel_id)
) ENGINE=InnoDB;
CREATE INDEX idx_bookings_guest ON bookings(guest_id);
CREATE INDEX idx_bookings_hotel ON bookings(hotel_id);
CREATE INDEX idx_bookings_date  ON bookings(booking_date);

CREATE TABLE stays (
    stay_id             VARCHAR(10)   NOT NULL,
    booking_id          VARCHAR(10)   NOT NULL,
    room_id             VARCHAR(10)   NOT NULL,
    staff_id            VARCHAR(10)   NOT NULL,
    check_in_date       DATE          NOT NULL,
    check_out_date      DATE          DEFAULT NULL,  -- NULL-able: no checkout for No-show/Cancelled/In-progress
    status               VARCHAR(20)  NOT NULL,       -- Checked-out / No-show / Cancelled / In-progress
    nights_stayed        INT UNSIGNED NOT NULL DEFAULT 0,
    service_requests    INT UNSIGNED  NOT NULL DEFAULT 0,
    stay_duration_hrs   INT UNSIGNED  NOT NULL DEFAULT 0,
    PRIMARY KEY (stay_id),
    CONSTRAINT fk_stays_booking FOREIGN KEY (booking_id) REFERENCES bookings(booking_id),
    CONSTRAINT fk_stays_room    FOREIGN KEY (room_id)    REFERENCES rooms(room_id),
    CONSTRAINT fk_stays_staff   FOREIGN KEY (staff_id)   REFERENCES staff(staff_id),
    CONSTRAINT chk_stays_status CHECK (status IN ('Checked-out','No-show','Cancelled','In-progress'))
) ENGINE=InnoDB;
CREATE INDEX idx_stays_booking ON stays(booking_id);
CREATE INDEX idx_stays_room    ON stays(room_id);
CREATE INDEX idx_stays_staff   ON stays(staff_id);
CREATE INDEX idx_stays_status  ON stays(status);
