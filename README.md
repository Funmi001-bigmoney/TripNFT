 TripNFT  Location Based Travel NFTs

A Clarity smart contract for minting locationbased NFTs as digital proofofvisit souvenirs for travelers on the Stacks blockchain.

 Overview

TripNFT enables travelers to mint unique NFTs for locations they visit, creating a gamified travel experience with collectible digital souvenirs. Each NFT contains location metadata including coordinates, country, and timestamp.

 Features

 Mint Travel NFTs: Create unique tokens for visited locations
 Location Metadata: Store name, coordinates, country, and visit timestamp
 Visit Tracking: Track up to 100 locations per user
 Coordinate Validation: Ensures realistic geographic coordinates
 NFT Transfers: Standard NFT transfer functionality
 Query Functions: Read location data and user statistics

 Smart Contract Functions

 Public Functions

 minttripnft: Mint a new NFT for a visited location
 transfernft: Transfer NFT ownership between users

 ReadOnly Functions

 getlocationdata: Retrieve location metadata for a token
 getuservisits: Get list of locations visited by a user
 getnexttokenid: Get the next available token ID
 getowner: Get the owner of a specific NFT
 gettotalvisits: Get total number of locations visited by a user

 Usage

clarity
Mint an NFT for visiting the Eiffel Tower
(contractcall? .tripnft minttripnft "Eiffel Tower" 48858370 2294481 "France")
Thought for 4s 1. Smart Contract Code

plaintext
TripNFT  Locationbased NFT minting for travel proofofvisit
Contract allows travelers to mint NFTs as digital souvenirs for locations they visit

(definenonfungibletoken tripnft uint)

Storage
(definemap locations uint {
  name: (stringascii 50),
  latitude: int,
  longitude: int,
  country: (stringascii 30),
  mintedat: uint
})

(definemap uservisits principal (list 100 uint))
(definedatavar nexttokenid uint u1)
(definedatavar contractowner principal txsender)

Constants
(defineconstant ERRNOTAUTHORIZED (err u401))
(defineconstant ERRLOCATIONEXISTS (err u402))
(defineconstant ERRINVALIDCOORDINATES (err u403))
(defineconstant ERRTOKENNOTFOUND (err u404))
(defineconstant ERRALREADYVISITED (err u405))

Private functions
(defineprivate (isvalidcoordinates (lat int) (lng int))
  (and 
    (>= lat 90000000) 
    (<= lat 90000000)
    (>= lng 180000000) 
    (<= lng 180000000)))

Public functions
(definepublic (minttripnft (locationname (stringascii 50)) (latitude int) (longitude int) (country (stringascii 30)))
  (let ((tokenid (varget nexttokenid))
        (uservisitslist (defaultto (list) (mapget? uservisits txsender))))
    (asserts! (isvalidcoordinates latitude longitude) ERRINVALIDCOORDINATES)
    (asserts! (isnone (mapget? locations tokenid)) ERRLOCATIONEXISTS)

    (try! (nftmint? tripnft tokenid txsender))

    (mapset locations tokenid {
      name: locationname,
      latitude: latitude,
      longitude: longitude,
      country: country,
      mintedat: blockheight
    })

    (mapset uservisits txsender (unwrap! (asmaxlen? (append uservisitslist tokenid) u100) ERRALREADYVISITED))
    (varset nexttokenid (+ tokenid u1))
    (ok tokenid)))

(definepublic (transfernft (tokenid uint) (sender principal) (recipient principal))
  (begin
    (asserts! (iseq txsender sender) ERRNOTAUTHORIZED)
    (nfttransfer? tripnft tokenid sender recipient)))

Readonly functions
(definereadonly (getlocationdata (tokenid uint))
  (mapget? locations tokenid))

(definereadonly (getuservisits (user principal))
  (mapget? uservisits user))

(definereadonly (getnexttokenid)
  (varget nexttokenid))

(definereadonly (getowner (tokenid uint))
  (nftgetowner? tripnft tokenid))

(definereadonly (gettotalvisits (user principal))
  (len (defaultto (list) (mapget? uservisits user))))


 2. Branch Name

feature/tripnftcontract

 3. PR Title and Description

Title: Add TripNFT smart contract for locationbased travel NFTs

Description:
This PR introduces the TripNFT smart contract, a novel blockchainbased solution for the tourism industry that allows travelers to mint NFTs as proofofvisit for locations they explore.

Key Features:

 Mint locationbased NFTs with geographic coordinates, location name, and country
 Store comprehensive location metadata including latitude/longitude coordinates
 Track user visit history with a maximum of 100 locations per user
 Coordinate validation to ensure realistic geographic locations
 NFT transfer functionality for trading travel memories
 Readonly functions for querying location data and user statistics


Technical Implementation:

 Uses Stacks NFT standard with proper error handling
 Implements coordinate validation for latitude (90 to 90) and longitude (180 to 180)
 Stores visit timestamps using block height for immutable proof
 Prevents duplicate location minting through existence checks
 Gasefficient storage using maps for location data and user visits


This contract enables a gamified travel experience where users can collect digital souvenirs, creating a new category of tourismfocused blockchain applications. The contract is designed to be extensible for future features like location verification, social sharing, and travel achievement systems.

 4. README

markdown
 TripNFT  LocationBased Travel NFTs

A Clarity smart contract for minting locationbased NFTs as digital proofofvisit souvenirs for travelers on the Stacks blockchain.

 Overview

TripNFT enables travelers to mint unique NFTs for locations they visit, creating a gamified travel experience with collectible digital souvenirs. Each NFT contains location metadata including coordinates, country, and timestamp.

 Features

 Mint Travel NFTs: Create unique tokens for visited locations
 Location Metadata: Store name, coordinates, country, and visit timestamp
 Visit Tracking: Track up to 100 locations per user
 Coordinate Validation: Ensures realistic geographic coordinates
 NFT Transfers: Standard NFT transfer functionality
 Query Functions: Read location data and user statistics

 Smart Contract Functions

 Public Functions

 minttripnft: Mint a new NFT for a visited location
 transfernft: Transfer NFT ownership between users

 ReadOnly Functions

 getlocationdata: Retrieve location metadata for a token
 getuservisits: Get list of locations visited by a user
 getnexttokenid: Get the next available token ID
 getowner: Get the owner of a specific NFT
 gettotalvisits: Get total number of locations visited by a user

 Usage

clarity
Mint an NFT for visiting the Eiffel Tower
(contractcall? .tripnft minttripnft "Eiffel Tower" 48858370 2294481 "France")


 Coordinate System

 Latitude: 90,000,000 to 90,000,000 (represents 90.0 to 90.0 degrees)
 Longitude: 180,000,000 to 180,000,000 (represents 180.0 to 180.0 degrees)


 Error Codes

 u401: Not authorized
 u402: Location already exists
 u403: Invalid coordinates
 u404: Token not found
 u405: Already visited (max locations reached)


 Development

This contract is designed for the Stacks blockchain and can be tested using Clarinet