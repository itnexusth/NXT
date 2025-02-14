// tableextension 60030 "NXT_Handheld Cue Ext" extends "BWK Handheld Cue"
// {
//     fields
//     {
//         field(60010; "NXT_Dissect Order"; Integer)
//         {
//             CalcFormula = count("BWK HH Transaction Header" where("BWK Document Type" = filter("Dissect Order")));
//             FieldClass = FlowField;
//             Caption = 'Dissect Order';
//             Editable = false;
//         }
//     }

//     keys
//     {
//         // Add changes to keys here
//     }

//     fieldgroups
//     {
//         // Add changes to field groups here
//     }

//     var
//         myInt: Integer;
// }