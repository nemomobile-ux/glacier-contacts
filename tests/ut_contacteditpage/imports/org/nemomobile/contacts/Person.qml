import QtQuick

// The properties of the real type that the pages use
QtObject {
    enum DetailType { NoType, PhoneNumberType, EmailAddressType, AddressType, WebsiteType, AnniversaryType, NoteType, NicknameType }
    enum DetailLabel { NoLabel, HomeLabel, WorkLabel }

    property string firstName
    property string middleName
    property string lastName
    property string companyName
    property string title
    property string role
    property string department
    property url avatarPath
    property url avatarUrl
    property var birthday: new Date(NaN)
    property var emailDetails: []
    property var phoneDetails: []
    property var addressDetails: []
    property var nicknameDetails: []
    property var websiteDetails: []
    property var anniversaryDetails: []
    property var noteDetails: []
    property bool dirty: false

    signal contactRemoved()

    function recalculateDisplayLabel() { }
}
