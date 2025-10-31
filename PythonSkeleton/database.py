#!/usr/bin/env python3
import psycopg2
user_details = None

#####################################################
##  Database Connection
#####################################################

'''
Connect to the database using the connection string
'''
def openConnection():
    # connection parameters - ENTER YOUR LOGIN AND PASSWORD HERE

    myHost = ""
    userid = ""
    passwd = ""
    
    # Create a connection to the database
    conn = None
    try:
        # Parses the config file and connects using the connect string
        conn = psycopg2.connect(database=userid, 
                                    user=userid,
                                    password=passwd,
                                    host=myHost)

    except psycopg2.Error as sqle:
        print("psycopg2.Error : " + sqle.pgerror)
    
    # return the connection to use
    return conn

'''
Validate salesperson based on username and password
'''
def checkLogin(login, password):
    global user_details
    conn = openConnection()
    cur = conn.cursor()
    cur.execute(
        "SELECT UserName, FirstName, LastName FROM Salesperson WHERE LOWER(UserName) = LOWER(%s) AND Password = %s",
        (login, password)
    )
    result = cur.fetchone()
    if result:
        user_details = {
            'userName': result[0],
            'firstName': result[1],
            'lastName': result[2]
        }
    cur.close()
    conn.close()
    return result


"""
    Retrieves the summary of car sales.

    This method fetches the summary of car sales from the database and returns it 
    as a collection of summary objects. Each summary contains key information 
    about a particular car sale.

    :return: A list of car sale summaries.
"""


class Summary:
    def __init__(self, make, model, availableUnits, soldUnits, soldTotalPrices, lastPurchaseAt):
        self.make = make
        self.model = model
        self.availableUnits = availableUnits
        self.soldUnits = soldUnits
        self.soldTotalPrices = soldTotalPrices
        self.lastPurchaseAt = lastPurchaseAt

def getCarSalesSummary():
    conn = openConnection()
    try:
        cur = conn.cursor()
        cur.execute("SELECT * FROM get_car_sales_summary()")
        rows = cur.fetchall()
        cur.close()
        # return rows
        result = []
        for row in rows:
            summary_obj = Summary(
                make=row[0],
                model=row[1],
                availableUnits=row[2],
                soldUnits=row[3],
                soldTotalPrices=row[4],
                lastPurchaseAt=row[5]
            )
            result.append(summary_obj)
        return result
    except Exception as e:
        print("Error in getCarSalesSummary:", e)
        return []
    finally:
        conn.close()


"""
    Finds car sales based on the provided search string.

    This method searches the database for car sales that match the provided search 
    string. See assignment description for search specification

    :param search_string: The search string to use for finding car sales in the database.
    :return: A list of car sales matching the search string.
"""
def findCarSales(searchString):
    global user_details
    conn = openConnection()
    try:
        cur = conn.cursor()
        if not searchString or not str(searchString).strip():
            name = f"{user_details['firstName']} {user_details['lastName']}"
            cur2 = conn.cursor()
            cur2.execute("SELECT UserName FROM Salesperson WHERE LOWER(TRIM(FirstName) || ' ' || TRIM(LastName)) = LOWER(%s)", (name,))
            row = cur2.fetchone()
            cur2.close()
            if row:
                cur.callproc('find_car_sales', [row[0]])
            else:
                return []
        else:
            name = ' '.join(str(searchString).strip().split())
            cur2 = conn.cursor()
            cur2.execute("SELECT UserName FROM Salesperson WHERE LOWER(TRIM(FirstName) || ' ' || TRIM(LastName)) = LOWER(%s)", (name,))
            row = cur2.fetchone()
            cur2.close()
            if row:
                cur.callproc('find_car_sales', [row[0]])
            else:
                cur.callproc('find_car_sales', [searchString])
        cols = [col[0] for col in cur.description]
        rows = cur.fetchall()
        results = [dict(zip(cols, row)) for row in rows]
        return results
    except Exception as e:
        print("Error in findCarSales:", e)
        return []
    finally:
        conn.close()


"""
    Adds a new car sale to the database.

    This method accepts a CarSale object, which contains all the necessary details 
    for a new car sale. It inserts the data into the database and returns a confirmation 
    of the operation.

    :param car_sale: The CarSale object to be added to the database.
    :return: A boolean indicating if the operation was successful or not.
"""
def addCarSale(make, model, builtYear, odometer, price):
    conn = openConnection()
    try:
        cur = conn.cursor()
        cur.execute("SELECT add_carsale_func(%s, %s, %s, %s, %s)", (make, model, builtYear, odometer, price))
        result = cur.fetchone()[0]
        conn.commit()
        return result
    except psycopg2.Error as sqle:
        if conn:
            conn.rollback()
        return False
    finally:
        if conn:
            conn.close()

"""
    Updates an existing car sale in the database.

    This method updates the details of a specific car sale in the database, ensuring
    that all fields of the CarSale object are modified correctly. It assumes that 
    the car sale to be updated already exists.

    :param car_sale: The CarSale object containing updated details for the car sale.
    :return: A boolean indicating whether the update was successful or not.
"""
def updateCarSale(carsaleid, customer, salesperson, saledate):
    conn = openConnection()
    try:
        cur = conn.cursor()
        cur.execute("SELECT update_carsale_func(%s, %s, %s, %s)", (carsaleid, customer, salesperson, saledate))
        result = cur.fetchone()[0]
        conn.commit()
        return result
    except Exception as e:
        if conn:
            conn.rollback()
        return False
    finally:
        if conn:
            conn.close()
