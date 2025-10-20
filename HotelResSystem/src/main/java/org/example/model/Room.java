package org.example.model;

public class Room {
    private String roomId;
    private String roomNumber;
    private String hotelId;
    private String type;
    private double price;
    private String availability;
    private String facilities;
    private String imagePath;

    public Room() {}

    public Room(String roomId, String roomNumber, String hotelId, String type, double price, String availability, String facilities) {
        this.roomId = roomId;
        this.roomNumber = roomNumber;
        this.hotelId = hotelId;
        this.type = type;
        this.price = price;
        this.availability = availability;
        this.facilities = facilities;
    }

    public Room(String roomId, String roomNumber, String hotelId, String type, double price, String availability, String facilities, String imagePath) {
        this.roomId = roomId;
        this.roomNumber = roomNumber;
        this.hotelId = hotelId;
        this.type = type;
        this.price = price;
        this.availability = availability;
        this.facilities = facilities;
        this.imagePath = imagePath;
    }

    public String getRoomId() {
        return roomId;
    }

    public void setRoomId(String roomId) {
        this.roomId = roomId;
    }

    public String getRoomNumber() {
        return roomNumber;
    }

    public void setRoomNumber(String roomNumber) {
        this.roomNumber = roomNumber;
    }

    public String getHotelId() {
        return hotelId;
    }

    public void setHotelId(String hotelId) {
        this.hotelId = hotelId;
    }

    public String getType() {
        return type;
    }

    public void setType(String type) {
        this.type = type;
    }

    public double getPrice() {
        return price;
    }

    public void setPrice(double price) {
        this.price = price;
    }

    public String getAvailability() {
        return availability;
    }

    public void setAvailability(String availability) {
        this.availability = availability;
    }

    public String getFacilities() {
        return facilities;
    }

    public void setFacilities(String facilities) {
        this.facilities = facilities;
    }

    public String getImagePath() {
        return imagePath;
    }

    public void setImagePath(String imagePath) {
        this.imagePath = imagePath;
    }
}