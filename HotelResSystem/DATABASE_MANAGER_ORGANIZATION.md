# DatabaseManager.java - Code Organization

## ACTIVE METHODS (Currently Used by Main Admin)

### Initialization Methods
- `getInstance()` - Singleton pattern
- `initializeDatabaseFeatures()` - Create functions and triggers
- `initializeCounters()` - Initialize ID counters

### Hotel Management (ACTIVE - Used in hotels-list.jsp, hotel-edit.jsp, etc.)
- `getAllHotels()` - Get all hotels
- `getHotelById(String hotelId)` - Get specific hotel
- `addHotel(Hotel hotel)` - Add new hotel
- `updateHotel(Hotel hotel)` - Update hotel
- `deleteHotel(String hotelId)` - Delete hotel
- `getHotelNameById(String hotelId)` - Get hotel name

### Room Management (ACTIVE - Used in rooms-list.jsp, room-edit.jsp, etc.)
- `getAllRooms()` - Get all rooms
- `getRoomById(String roomId)` - Get specific room
- `addRoom(Room room)` - Add new room
- `updateRoom(Room room)` - Update room
- `deleteRoom(String roomId)` - Delete room
- `getRoomsByHotelId(String hotelId)` - Get rooms for specific hotel
- `getRoomNumberById(String roomId)` - Get room number

### Admin Management (ACTIVE - Used in index.jsp for login)
- `getAdminByEmail(String email)` - Admin login

### Statistics & Reports (ACTIVE - Used in main-admin-dashboard.jsp)
- `getSystemAvgPrice()` - Average room price (uses stored function)
- `getCheapestRoomHotel()` - Hotel with cheapest room (uses stored function)
- `getExpensiveRoomHotel()` - Hotel with most expensive room (uses stored function)
- `getAverageRoomPrice()` - Average price calculation
- `getCheapestRoomPrice()` - Cheapest room price
- `getMostExpensiveRoomPrice()` - Most expensive room price

### Query Methods (ACTIVE - Used in JSP pages)
- `getRoomsWithHotelInfo()` - Rooms with hotel details (used in rooms-list.jsp)
- `getHotelStatistics()` - Hotel statistics (used in hotels-list.jsp)

---

## COMMENTED OUT METHODS (Not Used - Available if needed later)

### Tourist Methods (5 methods) - Only used in staff-admin-dashboard.jsp
- `getAllTourists()` 
- `getTouristById(String touristId)`
- `getTouristByEmail(String email)`
- `addTourist(Tourist tourist)`
- `updateTourist(Tourist tourist)`
- `getTouristNameById(String touristId)`
- `getTouristPhoneById(String touristId)`

### Reservation Methods (6 methods) - Only used in staff-admin-dashboard.jsp
- `getAllReservations()`
- `getReservationById(String reservationId)`
- `getReservationsByTouristId(String touristId)`
- `addReservation(Reservation reservation)`
- `updateReservation(Reservation reservation)`
- `deleteReservation(String reservationId)`

### Payment Methods (4 methods) - Not used anywhere
- `getAllPayments()`
- `getPaymentById(String paymentId)`
- `getPaymentByReservationId(String reservationId)`
- `addPayment(Payment payment)`

### Unused Query Methods (4 methods)
- `getLargeHotels()` - Hotels with >3 rooms
- `getPremiumRooms()` - Rooms above average price
- `getRoomCountByHotel(int hotelId)` - Room count by hotel
- `searchHotelsWithRoomCount(String searchTerm)` - Search hotels

### Unused Admin Methods (1 method)
- `getAdminById(String adminId)`

---

## FILE STRUCTURE RECOMMENDATION

```
DatabaseManager.java
├── [Lines 1-150] Class Setup & Initialization
│   ├── Instance variables
│   ├── Constructor
│   ├── getInstance()
│   ├── initializeDatabaseFeatures()
│   └── initializeCounters()
│
├── [Lines 151-450] ACTIVE METHODS - Main Admin
│   ├── Hotel Management (7 methods)
│   ├── Room Management (7 methods)
│   ├── Admin Management (1 method)
│   ├── Statistics (6 methods)
│   └── Query Methods (2 methods)
│
└── [Lines 451-1249] COMMENTED METHODS - Unused
    ├── Tourist Methods (7 methods)
    ├── Reservation Methods (6 methods)
    ├── Payment Methods (4 methods)
    ├── Unused Queries (4 methods)
    └── Unused Admin (1 method)
```

---

## NOTES

1. **All active methods are clearly marked and functional**
2. **All unused methods are commented with `// UNUSED` labels**
3. **Commented code can be easily uncommented if needed later**
4. **Total: ~23 active methods, ~22 commented methods**
5. **File is organized: Active code first, unused code at bottom**

---

## TO UNCOMMENT A METHOD LATER

Simply remove the `/*` and `*/` around the method and the `// UNUSED` comment above it.

Example:
```java
// UNUSED - Not used anywhere
/*public Tourist getTouristById(String touristId) {
    ...
}*/
```

Becomes:
```java
public Tourist getTouristById(String touristId) {
    ...
}
```
