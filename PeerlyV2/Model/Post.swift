//
//  Post.swift
//  PeerlyV2
//
//  Created by Shayan Bhatti on 2024-07-20.
//

import Foundation
import UIKit
import Firebase
import FirebaseCore
import FirebaseFirestore
import FirebaseAuth
import FirebaseStorage
import SwiftKeychainWrapper
import Swift

class Post {
    private var _username: String!
    private var _userProfilePicture: String!
    private var _postText: String!
    private var _postKey:  String!
    private var _postRef: DatabaseReference!
    private var _postTarget: String!
    private var _postAnswersNum: Int!
    private var _grade: String!
    
    var username: String {
        return _username
    }
    
    var userProfilePicture: String {
        return _userProfilePicture
    }
    
    var postText: String {
        return _postText
    }
    
    var postKey: String {
        return _postKey
    }
    var postTarget: String {
        return _postTarget
    }
    var postAnswersNum: Int {
        return _postAnswersNum
    }
    var grade: String {
        return _grade
    }
    
    init(postText: String, username: String, userProfilePicture: String, postTarget: String, postAnswersNum: Int, grade: String ) {
        _postText = postText
        _username = username
        _userProfilePicture = userProfilePicture
        _postTarget = postTarget
        _postAnswersNum = postAnswersNum
        _grade = grade
    }
    
    init(postKey: String, postData: Dictionary<String, AnyObject>) {
        _postKey = postKey
        
        if let username = postData["username"] as? String {
            _username = username
        }
        
        if let userProfilePicture = postData["userProfilePicture"] as? String {
            _userProfilePicture = userProfilePicture
        }
        
        if let postText = postData["postText"] as? String {
            _postText = postText
        }
        
        if let postTarget = postData["courseTarget"] as? String {
            _postTarget = postTarget
        }
        if let postAnswersNum = postData["answersNum"] as? Int {
            _postAnswersNum = postAnswersNum
        }
        if let grade = postData["grade"] as? String {
            _grade = grade
        }
        
        _postRef = Database.database().reference().child("posts").child(_postKey)
    }
    
   /* func answerCountAdjustment(){
        _postAnswersNum = postAnswersNum + 1
        _postRef.updateChildValues(["answersNum": _postAnswersNum])
    }*/
}
