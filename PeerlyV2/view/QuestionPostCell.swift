//
//  QuestionPostCell.swift
//  PeerlyV2
//
//  Created by Shayan Bhatti on 2024-07-19.
//

import UIKit
import Firebase
import FirebaseCore
import FirebaseFirestore
import FirebaseAuth
import SwiftKeychainWrapper
import Swift
import FirebaseStorage

class QuestionPostCell: UITableViewCell {
    
    @IBOutlet weak var userProfilePicture: UIImageView!
    @IBOutlet weak var username: UILabel!
    @IBOutlet weak var postText: UILabel!
    @IBOutlet weak var courseTargetButton: UIButton!
    @IBOutlet weak var answersButton: UIButton!
    
    @IBOutlet weak var answersNumLabel: UILabel!
    
    var post: Post!
    let currentUser = KeychainWrapper.standard.string(forKey: "KEY_UID")
    
    func makeCell(post : Post){
      self.post = post
        self.username.text = post.username + " Gr." + post.grade
        self.postText.text = post.postText
        self.courseTargetButton.setTitle(post.postTarget, for: .normal)
        self.answersNumLabel.text = String(post.postAnswersNum)
        
        let ref = Storage.storage().reference(forURL: post.userProfilePicture)
         ref.getData(maxSize: 1_00_000_000, completion: { (data, error) in
            if error != nil{
                print("imageLoadError -> Could Not Load")
            }else{
                if let imageData = data{
                    if let image = UIImage(data: imageData){
                        self.userProfilePicture.image = image
                    }
                }
            }
        })
        
    }

}
