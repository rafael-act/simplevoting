pragma solidity ^0.8.9;

contract SimpleVoting {
    uint counter = 0; //define a votação em aberto

    mapping(uint => mapping(uint => uint)) private _tally;
    mapping(uint => mapping(address => bool)) public hasVoted;
    mapping(uint => Ballot) private _ballots;

    struct Ballot {
        //questionario
        string question;
        string[] options;
        uint startTime;
        uint duration;
    }

    function createBallot(
        //criar nova enquete
        string memory question_,
        string[] memory options_,
        uint startTime_,
        uint duration_
    ) external {
        require(duration_ > 0, "A duracao tem que ser >0");
        require(options_.length >= 2, "No minimo 2 opcoes");
        _ballots[counter] = Ballot(question_, options_, startTime_, duration_);
        counter++; //incrementa o contador de votações
    }

    //retorna a enquete atual
    function getBallotByIndex(
        uint index_
    ) external view returns (Ballot memory ballot) {
        return ballot = _ballots[index_];
    }

    function cast(uint ballotIndex_, uint optionIndex_) external {
        require(
            !hasVoted[ballotIndex_][msg.sender],
            "Endereco ja votou nessa enquete "
        );

        Ballot memory ballot = _ballots[ballotIndex_];
        _tally[ballotIndex_][optionIndex_] += 1; //contador de votos
        hasVoted[ballotIndex_][msg.sender] = true;
    }

    //retorna a contagem de votos para uma opcao especifica
    function getTally(
        uint ballotIndex_,
        uint optionIndex_
    ) external view returns (uint) {
        return _tally[ballotIndex_][optionIndex_];
    }

    //retorna os resultados de uma enquete
    function results(uint ballotIndex_) external view returns (uint[] memory) {
        Ballot memory ballot = _ballots[ballotIndex_];
        uint len = ballot.options.length;
        uint[] memory result = new uint[](len);

        for (uint256 index = 0; index < len; index++) {
            result[index] = _tally[ballotIndex_][index];
        }

        return result;
    }

    function winners(uint ballotIndex_) external view returns (bool[] memory) {
        Ballot memory ballot = _ballots[ballotIndex_];
        uint len = ballot.options.length;
        uint[] memory result = new uint[](len);
        uint max;
        for (uint256 index = 0; index < len; index++) {
            if (result[index] > max) {
                max = result[index];
            }
        }
        bool[] memory winner = new bool[](len);
        for (uint256 index = 0; index < len; index++) {
            if (result[index] == max) {
                winner[index] = true;
            } 
        }
        return winner;  
    }
}
