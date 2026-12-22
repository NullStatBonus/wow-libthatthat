package main

import rego.v1

# Fixed, reviewed traces for the holdout. Do not regenerate these from a run.
expected := {
    "minor": "18",
    "localReply": "true",
    "logging": "true",
    "home": "nil,home",
    "optional": "nil,Ace3",
    "independent": "renderer,home,true,0",
    "form": "function,nil,binding,0",
    "versions": "2,18,newer,missing,5,older",
    "duplicate": "true",
    "layers": "F-,B-,A-,T75,F-,B-,A-,T75,I25,F12.5,F+,B12.5,B+,A12.5,A+,T75,I25",
    "edge": "F-,B50,B+,A-,T75,I25,F100,F+,B-,A100,A+,T75,I25",
    "invalid": "nil,nil,0",
    "transactions": "begin,stop,restore,cancel,begin,stop,restore,cancel,nil,begin,stop,restore,cancel,nil,begin,stop,write17,restore,cancel,nil",
    "selection": "true,A2,A2,B1",
    "cleanup": "2,0,nil,B1",
    "effects": "",
}

deny contains "Expected an observation object" if {
    not is_object(input)
}

deny contains msg if {
    some field, value in expected
    not input[field] == value
    msg := sprintf("Missing or incorrect %s observation", [field])
}

deny contains "Unexpected observation fields" if {
    is_object(input)
    count(object.keys(input) - object.keys(expected)) > 0
}
