package org.example.model;

public class Hotel {
    private String hotelId;
    private String name;
    private String location;
    private String contact;
    private int totalRooms;
    private String imagePath;

    public Hotel() {}

    public Hotel(String hotelId, String name, String location, String contact, int totalRooms) {
        this.hotelId = hotelId;
        this.name = name;
        this.location = location;
        this.contact = contact;
        this.totalRooms = totalRooms;
    }

    public Hotel(String hotelId, String name, String location, String contact, int totalRooms, String imagePath) {
        this.hotelId = hotelId;
        this.name = name;
        this.location = location;
        this.contact = contact;
        this.totalRooms = totalRooms;
        this.imagePath = imagePath;
    }

    public String getHotelId() {
        return hotelId;
    }

    public void setHotelId(String hotelId) {
        this.hotelId = hotelId;
    }

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public String getLocation() {
        return location;
    }

    public void setLocation(String location) {
        this.location = location;
    }

    public String getContact() {
        return contact;
    }

    public void setContact(String contact) {
        this.contact = contact;
    }

    public int getTotalRooms() {
        return totalRooms;
    }

    public void setTotalRooms(int totalRooms) {
        this.totalRooms = totalRooms;
    }

    public String getImagePath() {
        return imagePath;
    }

    public void setImagePath(String imagePath) {
        this.imagePath = imagePath;
    }
}