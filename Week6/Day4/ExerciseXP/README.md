# Week 6, Day 4: Advanced Excel Techniques (Exercises XP)

Each exercise is a separate Excel workbook. Open them in desktop Excel to use the PivotTables, PivotChart and slicers.

| Exercise | File | Techniques |
|---|---|---|
| 1 | `01 Beetle Length.xlsx` | `IF`, `AVERAGE`, `TEXT` |
| 2 | `02 Holiday Prices.xlsx` | PivotTable filters, drill-down |
| 3 | `03 Oscar Nominations.xlsx` | PivotTable, PivotChart, slicer |
| 4 (optional) | `04 House Search.xlsx` | Calculated field, grouping, % of column |
| 5 (optional) | `Filming over.xlsx` | One slicer connected to two PivotTables |

## Exercise 1: IF messages

- Average length (`B21`): `=AVERAGE(B4:B20)` = 6.69
- Message (`C4`, copied down): `=IF(B4>$B$21,"LONG","SHORT")`
- Challenge (`D4`, copied down): `=IF(C4="LONG","This sample is "&TEXT(B4-$B$21,"0.00")&" longer than average","")`

With `B4` = 20.7, `D4` shows "This sample is 14.01 longer than average" and 7 samples are LONG. With `B4` = 50.2 the average rises to 8.42 and only 2 samples stay LONG.

## Exercise 2: Holiday prices

The PivotTable is filtered to Travel Method = Plane and resorts beginning with S (helper column `=LEFT(B4,1)`).

| Resort | Average price |
|---|---|
| Santiago | 1259 |
| Seville | 243.50 |
| **Grand total** | **582** |

The drill-down shows 3 holidays: CH266H, NM9876Y and TH8956SP.

## Exercise 3: Oscar nominations by certificate

The PivotChart shows average nominations by certificate, with a Genre slicer. For Adventure films:

| 12 | 12A | 15 | 18 | PG | U |
|---|---|---|---|---|---|
| 1.18 | 1.33 | 3.15 | 0.43 | 1.36 | 3.38 |

## Exercise 4: House search

- Calculated field: `Total Rooms = Bedrooms + Bathrooms + 'Reception Rooms'` (360 rooms in total: 157 Urban, 203 Non-Urban)
- Location groups: Urban = Town or Village, Non-Urban = Countryside or Remote
- One garden size typed as "small" was corrected to "Small" so it is not counted as a separate size

Share of properties in each location group:

| Garden size | Urban | Non-Urban |
|---|---|---|
| Large | 11.5% | 50.0% |
| Medium | 46.2% | 33.3% |
| None | 7.7% | 0.0% |
| Small | 34.6% | 16.7% |

## Exercise 5: Australasian films

The Country slicer is set to Australia and New Zealand and controls both PivotTables: film count by genre and certificate, and average Oscar wins by certificate.

| 12A | 15 | 18 | PG | U | Overall |
|---|---|---|---|---|---|
| 2.67 | 2.00 | 0.00 | 2.00 | 1.00 | 1.80 |
