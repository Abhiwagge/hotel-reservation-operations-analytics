"""Hotel Reservation Operations Analytics

Analysis pipeline.

Scaffold generated from the Master Resume by the local Job Agent. Run it against your own copy of the dataset to reproduce the charts.
"""

import pandas as pd
import matplotlib.pyplot as plt

bookings = pd.read_csv('data/bookings.csv')

# 1. Repair the defects found in the raw export
bookings['arrival_date'] = (bookings['arrival_date']
                                .astype(str)
                                .str.replace(r'\r\n', '', regex=True)
                                .str.strip())
bookings['arrival_date'] = pd.to_datetime(bookings['arrival_date'],
                                      errors='coerce')
bookings['departure_date'] = pd.to_datetime(bookings['departure_date'],
                                        errors='coerce')

# 2. Validate the relationships the schema promises
print('duplicate booking ids:',
      bookings['booking_id'].duplicated().sum())
print('invalid stays:',
      (bookings['departure_date'] <= bookings['arrival_date']).sum())

by_room = bookings.groupby('room_type')['booking_id'].count()
print(by_room.sort_values(ascending=False))

by_room.plot(kind='bar', figsize=(8, 5), title='Bookings per room type')
plt.tight_layout()
plt.savefig('assets/bookings_per_room.png', dpi=150)
