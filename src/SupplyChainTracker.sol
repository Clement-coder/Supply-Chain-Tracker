// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

contract SupplyChainTracker {
    struct Product {
        string name;
        address manufacturer;
        uint256 createdAt;
        bool exists;
    }
    
    struct Stage {
        string name;
        string location;
        address handler;
        uint256 timestamp;
        string notes;
    }
    
    mapping(uint256 => Product) public products;
    mapping(uint256 => Stage[]) public productStages;
    mapping(address => bool) public authorizedHandlers;
    
    uint256 public nextProductId = 1;
    address public owner;
    
    event ProductCreated(uint256 indexed productId, string name, address indexed manufacturer);
    event StageAdded(uint256 indexed productId, string stageName, address indexed handler);
    event HandlerAuthorized(address indexed handler);
    
    modifier onlyOwner() {
        require(msg.sender == owner, "Not owner");
        _;
    }
    
    modifier onlyAuthorized() {
        require(authorizedHandlers[msg.sender] || msg.sender == owner, "Not authorized");
        _;
    }
    
    modifier productExists(uint256 productId) {
        require(products[productId].exists, "Product does not exist");
        _;
    }
    
    constructor() {
        owner = msg.sender;
        authorizedHandlers[msg.sender] = true;
    }
    
    function authorizeHandler(address handler) external onlyOwner {
        authorizedHandlers[handler] = true;
        emit HandlerAuthorized(handler);
    }
    
    function createProduct(string memory name) external onlyAuthorized {
        products[nextProductId] = Product({
            name: name,
            manufacturer: msg.sender,
            createdAt: block.timestamp,
            exists: true
        });
        
        // Add initial manufacturing stage
        productStages[nextProductId].push(Stage({
            name: "Manufacturing",
            location: "Factory",
            handler: msg.sender,
            timestamp: block.timestamp,
            notes: "Product created"
        }));
        
        emit ProductCreated(nextProductId, name, msg.sender);
        emit StageAdded(nextProductId, "Manufacturing", msg.sender);
        
        nextProductId++;
    }
    
    function addStage(
        uint256 productId,
        string memory stageName,
        string memory location,
        string memory notes
    ) external onlyAuthorized productExists(productId) {
        productStages[productId].push(Stage({
            name: stageName,
            location: location,
            handler: msg.sender,
            timestamp: block.timestamp,
            notes: notes
        }));
        
        emit StageAdded(productId, stageName, msg.sender);
    }
    
    function getProduct(uint256 productId) external view productExists(productId) returns (Product memory) {
        return products[productId];
    }
    
    function getStageCount(uint256 productId) external view productExists(productId) returns (uint256) {
        return productStages[productId].length;
    }
    
    function getStage(uint256 productId, uint256 stageIndex) external view productExists(productId) returns (Stage memory) {
        require(stageIndex < productStages[productId].length, "Stage does not exist");
        return productStages[productId][stageIndex];
    }
    
    function getAllStages(uint256 productId) external view productExists(productId) returns (Stage[] memory) {
        return productStages[productId];
    }
    
    function trackProduct(uint256 productId) external view productExists(productId) returns (
        Product memory product,
        Stage[] memory stages
    ) {
        return (products[productId], productStages[productId]);
    }
}
