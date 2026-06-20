// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title ProvenanceRegistry
/// @notice Immutable, on-chain registry of authentic media fingerprints for TrustLens.
/// @dev    Verified institutions anchor a content hash (SHA-256) + perceptual hash (dHash)
///         plus a metadata URI. Verification (exact match) is done on-chain; perceptual
///         (Hamming-distance) tamper matching is done off-chain by the client, since
///         bitwise distance comparisons over the full registry are impractical on-chain.
///         Chain-agnostic: deploy unchanged to Base Sepolia, Polygon Amoy, or any EVM chain.
contract ProvenanceRegistry {
    struct Record {
        bytes32 contentHash;     // SHA-256 of the original media, packed into bytes32
        bytes32 perceptualHash;  // dHash / pHash, packed (off-chain Hamming comparison)
        address publisher;       // institution that anchored it
        uint64  timestamp;       // block time of anchoring
        string  metadataURI;     // title / institution / media type, or an IPFS URI
        bool    exists;
    }

    address public owner;
    mapping(bytes32 => Record) private records;          // contentHash => Record
    mapping(address => bool)   public verifiedInstitutions;
    uint256 public totalRecords;

    event MediaRegistered(
        bytes32 indexed contentHash,
        address indexed publisher,
        bytes32 perceptualHash,
        uint64  timestamp,
        string  metadataURI
    );
    event InstitutionVerified(address indexed institution, bool status);
    event OwnershipTransferred(address indexed from, address indexed to);

    error NotOwner();
    error AlreadyRegistered();
    error EmptyHash();
    error ZeroAddress();

    modifier onlyOwner() {
        if (msg.sender != owner) revert NotOwner();
        _;
    }

    constructor() {
        owner = msg.sender;
        verifiedInstitutions[msg.sender] = true; // deployer is a verified institution by default
        emit InstitutionVerified(msg.sender, true);
    }

    /// @notice Grant or revoke an institution's verified status.
    function setInstitutionVerified(address institution, bool status) external onlyOwner {
        if (institution == address(0)) revert ZeroAddress();
        verifiedInstitutions[institution] = status;
        emit InstitutionVerified(institution, status);
    }

    /// @notice Anchor an authentic media fingerprint on-chain.
    /// @param contentHash    SHA-256 of the original media (bytes32).
    /// @param perceptualHash dHash of the media for off-chain tamper matching (bytes32, may be 0 for non-images).
    /// @param metadataURI    Free-form metadata (title, institution, media type) or an IPFS URI.
    function registerMedia(
        bytes32 contentHash,
        bytes32 perceptualHash,
        string calldata metadataURI
    ) external {
        if (contentHash == bytes32(0)) revert EmptyHash();
        if (records[contentHash].exists) revert AlreadyRegistered();

        records[contentHash] = Record({
            contentHash:    contentHash,
            perceptualHash: perceptualHash,
            publisher:      msg.sender,
            timestamp:      uint64(block.timestamp),
            metadataURI:    metadataURI,
            exists:         true
        });
        unchecked { totalRecords++; }

        emit MediaRegistered(contentHash, msg.sender, perceptualHash, uint64(block.timestamp), metadataURI);
    }

    /// @notice Look up a record by its content hash. The core verification primitive.
    function getRecord(bytes32 contentHash)
        external
        view
        returns (
            bool    exists,
            address publisher,
            uint64  timestamp,
            bytes32 perceptualHash,
            string memory metadataURI,
            bool    publisherVerified
        )
    {
        Record storage r = records[contentHash];
        return (
            r.exists,
            r.publisher,
            r.timestamp,
            r.perceptualHash,
            r.metadataURI,
            verifiedInstitutions[r.publisher]
        );
    }

    /// @notice Cheap existence check for an exact (authentic) match.
    function isRegistered(bytes32 contentHash) external view returns (bool) {
        return records[contentHash].exists;
    }

    function transferOwnership(address newOwner) external onlyOwner {
        if (newOwner == address(0)) revert ZeroAddress();
        emit OwnershipTransferred(owner, newOwner);
        owner = newOwner;
    }
}
