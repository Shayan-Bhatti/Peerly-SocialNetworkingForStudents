//
//  AnswersPostViewController.swift
//  PeerlyV2
//
//  Created by Shayan Bhatti on 2024-07-29.
//

import UIKit
import Firebase
import FirebaseCore
import FirebaseFirestore
import FirebaseAuth
import FirebaseStorage
import SwiftKeychainWrapper
import Swift

class AnswersPostViewController: UIViewController {
    @IBOutlet weak var postText: UITextView!
    
    @IBOutlet weak var userImage: circleView!
    var respectivePostId: String!
    var currentCourseTarget: String!
    var currentPostCourseTargetOP: String!
    @IBOutlet weak var textView: UITextView!
    var currentPostCourseTarget: String!
    var currentUserImgURL: String!
    var userUsername: String!
    @IBOutlet weak var usernameLabelText: UILabel!
    var post: Post!
    override func viewDidLoad() {
        super.viewDidLoad()
        textView.layer.cornerRadius = 20
        textView.layer.masksToBounds = true
        getUserData()
        // Do any additional setup after loading the view.
    }
    func getUserData(){
        let userUid = KeychainWrapper.standard.string(forKey: "KEY_UID")
        
        Database.database().reference().child("users").child(userUid!).observe(DataEventType.value, with: { snapshot in
            if let postDict = snapshot.value as? [String : AnyObject] {
                self.currentUserImgURL = (postDict["userProfilePicture"] as! String)
                self.userUsername = (postDict["username"] as! String)
                self.uploadUserData(self.currentUserImgURL, self.userUsername)
            }
        })
        
    }
        func uploadUserData(_ userImageUrl: String, _ userUsernameText: String){
            let httpsReference = Storage.storage().reference(forURL: userImageUrl)
            
            httpsReference.getData(maxSize: 1 * 1024 * 1024) { data, error in
                if let error = error {
                    // Uh-oh, an error occurred!
                } else {
                    // Data for "images/island.jpg" is returned
                    let image = UIImage(data: data!)
                    self.userImage.image = image
                    self.usernameLabelText.text = userUsernameText
                }
            }
        }
    
    @IBAction func post(_ sender: AnyObject) {
        let userID = Auth.auth().currentUser?.uid
        Database.database().reference().child("users").child(userID!).observeSingleEvent(of: .value, with: { (snapshot) in
            
            let data = snapshot.value as! Dictionary<String, AnyObject>
            let username = data["username"]
            let userProfilePicture = data["userProfilePicture"]
            
            let post: Dictionary<String, AnyObject> = [
                "username": username as AnyObject,
                "userProfilePicture": userProfilePicture as AnyObject,
                "postText": self.postText.text as AnyObject
            ]
            
            let firebasePost = Database.database().reference().child("textPosts").child(self.respectivePostId!).child("answers").childByAutoId()
            firebasePost.setValue(post)
            self.navigationController?.popViewController(animated: true)
        }) { (error) in
            print(error.localizedDescription)
        }
        
        }
    @IBAction func postAnswerPressed(_ sender: Any) {
        let answerRef = Database.database().reference().child("textPosts").child(self.respectivePostId!).child("answersNum")
        
        
        answerRef.observeSingleEvent(of: .value, with: { (snapshot) in
            if var answersNum = snapshot.value as? Int {
                answersNum+=1
                answerRef.setValue(answersNum)
            }
            
        })
        
        let courseRef = Database.database().reference().child("textPosts").child(self.respectivePostId!).child("courseTarget")
        
        
        courseRef.observeSingleEvent(of: .value, with: { (snapshot) in
            if var course = snapshot.value as? String {
                self.currentPostCourseTarget = course
                
                let targettedAnswerRef = Database.database().reference().child("specificTextPosts").child(self.currentPostCourseTarget!).child(self.respectivePostId!).child("answersNum")
                targettedAnswerRef.observeSingleEvent(of: .value, with: { (snapshot) in
                    print("here." + self.currentPostCourseTarget)
                    if var tarAnswersNum = snapshot.value as? Int {
                        print("there")
                        tarAnswersNum+=1
                        targettedAnswerRef.setValue(tarAnswersNum)
                    }
                    
                })
            }
            
        })
        
        
        
    }
        
}
    
