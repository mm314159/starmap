// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

contract StarMap {
    struct Review {
        address reviewer;
        address target;
        uint8 stars;
        string review;
        string category;
        uint256 createdAt;
    }

    Review[] public reviews;
    mapping(address => uint256[]) private given;
    mapping(address => uint256[]) private received;
    mapping(address => mapping(address => bool)) public hasReviewed;
    mapping(address => uint256) public totalStars;
    mapping(address => uint256) public reviewCount;

    function rate(address target, uint8 stars, string calldata review, string calldata category) external returns (uint256) {
        require(target != msg.sender, "Can't rate yourself");
        require(stars >= 1 && stars <= 5, "Stars 1-5");
        require(!hasReviewed[msg.sender][target], "Already reviewed");
        hasReviewed[msg.sender][target] = true;
        uint256 id = reviews.length;
        reviews.push(Review(msg.sender, target, stars, review, category, block.timestamp));
        given[msg.sender].push(id);
        received[target].push(id);
        totalStars[target] += stars;
        reviewCount[target]++;
        return id;
    }

    function getAvg(address addr) external view returns (uint256 avg, uint256 count) {
        count = reviewCount[addr];
        avg = count > 0 ? totalStars[addr] / count : 0;
    }

    function getReview(uint256 id) external view returns (Review memory) { return reviews[id]; }
    function getReceived(address addr) external view returns (uint256[] memory) { return received[addr]; }
    function totalReviews() external view returns (uint256) { return reviews.length; }
}
