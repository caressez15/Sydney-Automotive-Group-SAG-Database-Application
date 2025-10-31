# Sydney Automotive Group (SAG) Database Application
# 悉尼汽车集团 (SAG) 数据库应用

## 📖 Project Description / 项目描述

This project involves building a database-backed web application for a fictional car dealership, the "Sydney Automotive Group" (SAG). The application provides a simple web interface for salespeople to log in, view an aggregated summary of car sales, search for specific cars, add new cars to the inventory, and update existing car sale records.

本项目为一个虚构的汽车经销商“悉尼汽车集团”(SAG) 构建了一个由数据库支持的 Web 应用程序。该应用为销售人员提供了一个简单的网页界面，用于登录、查看汽车销售的聚合摘要、搜索特定汽车、添加新车库存 以及更新现有的汽车销售记录。

The core task was to implement the data access layer (`database.py`) by writing complex SQL queries and functions to handle all business logic, connecting a Python-based backend to a PostgreSQL database.
核心任务是通过编写复杂的 SQL 查询和函数来处理所有业务逻辑，实现数据访问层 (`database.py`)，从而将基于 Python 的后端连接到 PostgreSQL 数据库。

## 🛠️ Technology Stack / 技术栈

* **Backend:** Python
* **Web Framework:** Flask
* **Database:** PostgreSQL
* **DB-API Adapter:** `psycopg2`
* **Language:** SQL (including stored procedures/functions)

## ✨ Key Features / 核心功能

* **Salesperson Authentication:** Secure login for authorized users.
    * **销售人员身份验证:** 授权用户的安全登录。
* **Car Sales Summary:** An aggregated dashboard showing available units, sold units, total sales, and last purchase date, grouped by car make and model.
    * **汽车销售摘要:** 一个聚合仪表板，按汽车品牌和型号分组显示可用单元、已售单元、总销售额和最后购买日期。
* **Detailed Car Sales Search:** A search feature to find specific car sales by keyword (make, model, buyer, or salesperson) with complex sorting logic (e.g., available cars first, then sold cars by date) and date-based filtering (excluding sales older than 3 years).
    * **详细的汽车销售搜索:** 按关键字（品牌、型号、买家或销售人员）搜索特定汽车销售记录，支持复杂的排序逻辑（例如，可用汽车在前，已售汽车按日期排序） 和基于日期的过滤（排除超过3年的销售记录）。
* **Add New Car:** A form to add new cars to the database for sale.
    * **添加新车:** 用于向数据库添加待售新车的表单。
* **Update Car Sale:** A form to update a car's record with buyer, salesperson, and sale date information.
    * **更新汽车销售:** 用于更新汽车记录（包括买家、销售人员和销售日期）的表单。

## 🚀 Setup and Running / 安装与运行

1.  **Ensure you have PostgreSQL installed and running.**
    * 确保已安装并运行 PostgreSQL。

2.  **Create the database and run the `SAGschema.sql` file** to set up the tables and stored procedures.
    * 创建数据库，并运行 `SAGschema.sql` 文件来创建表和存储过程。

3.  **Install the required Python packages:**
    * 安装所需的 Python 包：
    ```bash
    pip install psycopg2-binary flask
    ```

4.  **Update the database connection details** (username/password) in `main.py`.
    * 在 `main.py` 中更新数据库连接信息 (用户名/密码)。

5.  **Run the application:**
    * 运行应用：
    ```bash
    python main.py
    ```

6.  **Access the application** in your browser at `http://127.0.0.1:5001/`
    * 在浏览器中访问 `http://127.0.0.1:5001/`
