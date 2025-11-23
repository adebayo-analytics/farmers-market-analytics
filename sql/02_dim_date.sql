-- 02_dim_date.sql (no CTE version)
USE `fm_analytics`;

-- 1) Create the table (clean + backticked)
DROP TABLE IF EXISTS `dim_date`;
CREATE TABLE `dim_date` (
  `date_key`     DATE      NOT NULL,
  `yr`           SMALLINT  NOT NULL,
  `mn`           TINYINT   NOT NULL,
  `day_of_month` TINYINT   NOT NULL,
  `month_name`   CHAR(3)   NOT NULL,
  `year_month`   CHAR(7)   NOT NULL,
  `qtr`          TINYINT   NOT NULL,
  `dow`          TINYINT   NOT NULL,
  PRIMARY KEY (`date_key`),
  KEY `ix_dim_date_year_month` (`year_month`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 2) Stored procedure to (re)fill dim_date from stg_sales range (+30d buffer)
DELIMITER //
DROP PROCEDURE IF EXISTS `populate_dim_date`//
CREATE PROCEDURE `populate_dim_date`()
BEGIN
  DECLARE d DATE;

  -- derive start/end from your data + 30-day buffer
  SET @min_d := (SELECT MIN(DATE(`sale_datetime`)) FROM `stg_sales`);
  SET @max_d := (SELECT MAX(DATE(`sale_datetime`)) FROM `stg_sales`);
  SET @start := DATE_SUB(COALESCE(@min_d, CURDATE()), INTERVAL 30 DAY);
  SET @end   := DATE_ADD(GREATEST(COALESCE(@max_d, CURDATE()), CURDATE()), INTERVAL 30 DAY);

  -- clear existing rows
  DELETE FROM `dim_date`;

  -- loop from @start to @end inclusive
  SET d = @start;
  WHILE d <= @end DO
    INSERT INTO `dim_date`
      (`date_key`,`yr`,`mn`,`day_of_month`,`month_name`,`year_month`,`qtr`,`dow`)
    VALUES
      (d, YEAR(d), MONTH(d), DAY(d),
       UPPER(DATE_FORMAT(d, '%b')),
       DATE_FORMAT(d, '%Y-%m'),
       QUARTER(d),
       DAYOFWEEK(d));
    SET d = DATE_ADD(d, INTERVAL 1 DAY);
  END WHILE;
END//
DELIMITER ;

-- 3) Populate now
CALL `populate_dim_date`();


















 


























  







