// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract UTXOBlockchain {

    uint256 public constant INITIAL_UTXO_AMOUNT = 100 ether;

    struct UTXO {
        uint256 id;
        address owner;
        uint256 amount;
        bool spent;
    }

    uint256 public nextId;

    mapping(uint256 => UTXO) public utxos;
    mapping(address => bool) public hasClaimedInitialUTXO;

    event UTXOCreated(
        uint256 indexed id,
        address indexed owner,
        uint256 amount
    );

    event TransactionExecuted(
        address indexed from,
        address indexed to,
        uint256 amount
    );

    constructor() {

        createInitialUTXO(msg.sender, 1000 ether);
    }

    function createInitialUTXO(
        address owner,
        uint256 amount
    ) internal {

        utxos[nextId] = UTXO({
            id: nextId,
            owner: owner,
            amount: amount,
            spent: false
        });

        emit UTXOCreated(nextId, owner, amount);

        nextId++;
    }

    function getBalance(address user)
        public
        view
        returns (uint256 balance)
    {
        for (uint256 i = 0; i < nextId; i++) {

            UTXO memory u = utxos[i];

            if (u.owner == user && !u.spent) {
                balance += u.amount;
            }
        }
    }

    function transferUTXO(
        uint256 utxoId,
        address receiver,
        uint256 amount
    ) public {

        UTXO storage senderUTXO = utxos[utxoId];

        require(!senderUTXO.spent, "UTXO already spent");
        require(senderUTXO.owner == msg.sender, "Not owner");
        require(senderUTXO.amount >= amount, "Insufficient balance");

        senderUTXO.spent = true;

        // Receiver UTXO
        utxos[nextId] = UTXO({
            id: nextId,
            owner: receiver,
            amount: amount,
            spent: false
        });

        emit UTXOCreated(nextId, receiver, amount);

        nextId++;

        // Change UTXO
        uint256 change = senderUTXO.amount - amount;

        if (change > 0) {

            utxos[nextId] = UTXO({
                id: nextId,
                owner: msg.sender,
                amount: change,
                spent: false
            });

            emit UTXOCreated(nextId, msg.sender, change);

            nextId++;
        }

        emit TransactionExecuted(
            msg.sender,
            receiver,
            amount
        );
    }

    function claimInitialUTXO() public {

        require(!hasClaimedInitialUTXO[msg.sender], "Initial UTXO already claimed");

        hasClaimedInitialUTXO[msg.sender] = true;
        createInitialUTXO(msg.sender, INITIAL_UTXO_AMOUNT);
    }

    function addInitialUTXO(address owner, uint256 amount) public {

        require(owner != address(0), "Invalid owner");
        createInitialUTXO(owner, amount);
    }

    function getUTXO(uint256 id)
        public
        view
        returns (
            uint256,
            address,
            uint256,
            bool
        )
    {
        UTXO memory u = utxos[id];

        return (
            u.id,
            u.owner,
            u.amount,
            u.spent
        );
    }
}
