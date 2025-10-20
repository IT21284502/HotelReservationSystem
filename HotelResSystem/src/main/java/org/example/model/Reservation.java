package org.example.model;

import java.time.LocalDate;
import java.time.format.DateTimeFormatter;

public class Reservation {
    private String reservationId;
    private String touristId;
    private String roomId;
    private String status;
    private double totalPrice;
    private int numOfGuests;
    private LocalDate checkInDate;
    private LocalDate checkOutDate;
    private String paymentStatus;
    private String phone;
    private String hotelNameLocation;

    public Reservation() {}

    public Reservation(String reservationId, String touristId, String roomId, String status, 
                      double totalPrice, int numOfGuests, LocalDate checkInDate, LocalDate checkOutDate, 
                      String paymentStatus, String phone) {
        this.reservationId = reservationId;
        this.touristId = touristId;
        this.roomId = roomId;
        this.status = status;
        this.totalPrice = totalPrice;
        this.numOfGuests = numOfGuests;
        this.checkInDate = checkInDate;
        this.checkOutDate = checkOutDate;
        this.paymentStatus = paymentStatus;
        this.phone = phone;
    }

    public String getReservationId() {
        return reservationId;
    }

    public void setReservationId(String reservationId) {
        this.reservationId = reservationId;
    }

    public String getTouristId() {
        return touristId;
    }

    public void setTouristId(String touristId) {
        this.touristId = touristId;
    }

    public String getRoomId() {
        return roomId;
    }

    public void setRoomId(String roomId) {
        this.roomId = roomId;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public double getTotalPrice() {
        return totalPrice;
    }

    public void setTotalPrice(double totalPrice) {
        this.totalPrice = totalPrice;
    }

    public int getNumOfGuests() {
        return numOfGuests;
    }

    public void setNumOfGuests(int numOfGuests) {
        this.numOfGuests = numOfGuests;
    }

    public LocalDate getCheckInDate() {
        return checkInDate;
    }

    public void setCheckInDate(LocalDate checkInDate) {
        this.checkInDate = checkInDate;
    }

    public LocalDate getCheckOutDate() {
        return checkOutDate;
    }

    public void setCheckOutDate(LocalDate checkOutDate) {
        this.checkOutDate = checkOutDate;
    }

    public String getPaymentStatus() {
        return paymentStatus;
    }

    public void setPaymentStatus(String paymentStatus) {
        this.paymentStatus = paymentStatus;
    }

    public String getPhone() {
        return phone;
    }

    public void setPhone(String phone) {
        this.phone = phone;
    }

    public String getHotelNameLocation() {
        return hotelNameLocation;
    }

    public void setHotelNameLocation(String hotelNameLocation) {
        this.hotelNameLocation = hotelNameLocation;
    }

    public String getCheckInDateFormatted() {
        return checkInDate != null ? checkInDate.format(DateTimeFormatter.ofPattern("yyyy/MM/dd")) : "";
    }

    public String getCheckOutDateFormatted() {
        return checkOutDate != null ? checkOutDate.format(DateTimeFormatter.ofPattern("yyyy/MM/dd")) : "";
    }
}
