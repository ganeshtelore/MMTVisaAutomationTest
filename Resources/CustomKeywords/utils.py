import random

from robot.api.deco import keyword
from openpyxl import load_workbook
import openpyxl
import datetime
from datetime import datetime
from calendar import monthrange


@keyword("Fetch TestData By Id")
def fetch_testdata_by_country(file_path, data):
    try:
        workbook = load_workbook(file_path)
        sheet = workbook.active
        header = [cell.value for cell in sheet[1]]

        for row in sheet.iter_rows(min_row=2, values_only=True):
            if str(row[0]).strip().lower() == str(data).strip().lower():
                data_dict = {}
                for col_name, value in zip(header, row):
                    if value and ',' in str(value):
                        data_dict[col_name] = [item.strip() for item in value.split(',')]
                    else:
                        data_dict[col_name] = value
                data_dict["status"] = True
                return data_dict

        return {"status": False, "msg": f"Target value '{data}' not found in the Excel file."}

    except Exception as e:
        return {"status": "ERROR", "msg": str(e)}

@keyword("Selected Day Fetcher")
def selected_day_fetcher(start_day, end_day):
    try:
        today = datetime.today()
        year = today.year
        month = today.month

        start_day = int(start_day)
        end_day = int(end_day)

        last_day_current_month = monthrange(year, month)[1]
        if start_day < 1 or start_day > last_day_current_month:
            return {
                "status": "ERROR",
                "msg": f"Start day {start_day} is invalid for current month"
            }

        if month == 12:
            next_month = 1
            next_year = year + 1
        else:
            next_month = month + 1
            next_year = year

        last_day_next_month = monthrange(next_year, next_month)[1]
        if end_day < 1 or end_day > last_day_next_month:
            return {
                "status": "ERROR",
                "msg": f"End day {end_day} is invalid for next month"
            }

        start_date = datetime(year, month, start_day)
        end_date = datetime(next_year, next_month, end_day)

        return {
            "status": "OK",
            "startdate": start_date.strftime("%d/%m/%Y"),
            "enddate": end_date.strftime("%d/%m/%Y")
        }

    except Exception as e:
        return {
            "status": "ERROR",
            "msg": str(e)
        }

@keyword("Day Name Fetcher")
def day_name_fetcher(start_date, end_date):
    try:
        def parse_date(date_str):
            try:
                return datetime.strptime(date_str, "%d/%m/%Y")
            except ValueError:
                return datetime.strptime(date_str, "%a, %d %b %Y")

        start_dt = parse_date(start_date)
        end_dt = parse_date(end_date)

        start_day = start_dt.strftime("%A")
        end_day = end_dt.strftime("%A")

        start_display = start_dt.strftime("%a, %d %b %Y")
        end_display = end_dt.strftime("%a, %d %b %Y")

        return {
            "startday": start_day,
            "endday": end_day,
            "start_display": start_display,
            "end_display": end_display
        }

    except Exception as e:
        return {
            "status": "ERROR",
            "msg": str(e)
        }


@keyword("Available Dates Checker")
def available_dates_checker(avl_dates, date_inp):
    try:
        available_dates = avl_dates.get("AvailableDates", [])
        date_check = str(date_inp)

        for date in available_dates:
            if str(date) == date_check:
                return True

        return False

    except Exception:
        return False


@keyword("Display Date Formatter")
def display_date_formatter(date_input1, date_input2, month_offset=0):
    try:
        date_input1 = str(date_input1)
        date_input2 = str(date_input2)
        def parse_date(date_input):
            if isinstance(date_input, str):
                try:
                    return datetime.strptime(date_input, "%d/%m/%Y")
                except ValueError:
                    return datetime.strptime(date_input, "%Y-%m-%d %H:%M:%S")
            return date_input

        dt1 = parse_date(date_input1)
        dt2 = parse_date(date_input2)

        today = datetime.today()
        base_year = today.year
        base_month = today.month + int(month_offset)

        while base_month > 12:
            base_month -= 12
            base_year += 1

        next_month = base_month + 1
        next_year = base_year
        if next_month > 12:
            next_month = 1
            next_year += 1

        def is_valid_month(dt):
            if dt.year == base_year and dt.month == base_month:
                return True
            if dt.year == next_year and dt.month == next_month:
                return True
            return False

        date1_found = is_valid_month(dt1)
        date2_found = is_valid_month(dt2)
        print("DT1:", dt1)
        print("DT2:", dt2)
        print("DT2 < DT1 ?", dt2 < dt1)

        if dt2 < dt1:
            return {"status": "ERROR", "msg": "Return date before departure"}


        return {
            "status": "OK",
            "start_display": dt1.strftime("%a %b %d %Y"),
            "end_display": dt2.strftime("%a %b %d %Y"),
            "start_datefound": date1_found,
            "end_datefound": date2_found,
            "start_year": dt1.year,
            "start_month": dt1.month,
            "start_day": dt1.day,
            "end_year": dt2.year,
            "end_month": dt2.month,
            "end_day": dt2.day,
            "base_year": base_year,
            "base_month": base_month,
            "dept_date_verified": f"{dt1.strftime('%a,')} {dt1.day} {dt1.strftime('%b')} {dt1.year}",
            "return_date_verified": f"{dt2.strftime('%a, ')}{dt2.day} {dt2.strftime('%b')} {dt2.year}",
        }

    except Exception as e:
        return {
            "status": "ERROR",
            "msg": str(e),
            "start_datefound": False,
            "end_datefound": False
        }

@keyword("Traveller Details Checker")
def traveller_details_checker(fm_name, last_name, gender):
    fullname = fm_name + " " + last_name
    #dob = str(dob)
    #age = datetime.now().year - int(dob[-4:])
    mygender = ""
    if gender == "Male":
        mygender = "M"
    else:
        mygender = "F"
    return {"fullname": fullname, "gender": mygender}



@keyword("Fetch Testdata By Id II")
def fetch_testdata_by_id_ii(excel_file_path, sheet_name, tc_id):
    try:
        wb = openpyxl.load_workbook(excel_file_path)
        ws = wb[sheet_name]
        headers = [cell.value for cell in ws[1]]

        tc_id_column_index = None
        for idx, header in enumerate(headers, start=1):
            if header and str(header).upper() in ['TC_ID', 'TEST_ID', '${TC_ID}', '${TEST_ID}', 'tc_id']:
                tc_id_column_index = idx
                break

        if tc_id_column_index is None:
            raise ValueError(f"TC_ID column not found in Excel headers: {headers}")

        test_data = {}
        for row_idx, row in enumerate(ws.iter_rows(min_row=2, values_only=False), start=2):
            if str(row[tc_id_column_index - 1].value).strip() == str(tc_id).strip():
                for col_idx, header in enumerate(headers, start=1):
                    if header:
                        clean_header = str(header).replace('${', '').replace('}', '').strip()
                        test_data[clean_header] = row[col_idx - 1].value
                break

        if not test_data:
            raise ValueError(f"Test Case ID '{tc_id}' not found in Excel file")

        wb.close()
        return test_data

    except Exception as e:
        raise Exception(f"Error fetching test data for TC_ID '{tc_id}': {str(e)}")


@keyword("Create Dict With Dot Access")
def create_dict_with_dot_access(data_dict):
    class DotDict:
        def __init__(self, d):
            for key, value in d.items():
                setattr(self, key, value)
        def __getitem__(self, key):
            return getattr(self, key)
        def __str__(self):
            return str(self.__dict__)

    return DotDict(data_dict)

@keyword('Random DOB Generator')
def random_dob_generator():
    day = random.randint(1, 30)
    month = random.randint(1, 12)
    year = random.randint(1950, 2008)
    dob = f"{day:02d}-{month:02d}-{year}"
    return dob


@keyword('Charges Calculator')
def charges_calculator(count, per_person_charge):
    return int(count) * int(per_person_charge)
