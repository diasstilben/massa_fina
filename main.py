import pygame 
from pygame.locals import *
from sys import exit 
from random import randint 

pygame.init()

largura = 640
altura = 480
x = 0
y = 0 

velocidade = 3

bloco_largura = 30
bloco_altura = 40

contador = 0

fonte = pygame.font.SysFont("Arial", 36)

alvo = pygame.Rect(300, 200, 30, 30)

img_jogador = pygame.image.load("imagens/jogador.png")
img_alvo = pygame.image.load("imagens/alvo.png")
img_fundo = pygame.image.load("imagens/fundo.png")

tela = pygame.display.set_mode((largura,altura))

pygame.display.set_caption('Jogo')

relogio = pygame.time.Clock()

while True: #Loop principal do jogo

    img_rotacionada = img_jogador

    for event in pygame.event.get():
        if event.type == QUIT:
            pygame.quit()
            exit()
    
    teclas = pygame.key.get_pressed()
    if teclas[K_a]:
        x -= velocidade 
        img_rotacionada = pygame.transform.rotate(img_jogador, 90)   
    if teclas[K_d]:
        x += velocidade
        img_rotacionada = pygame.transform.rotate(img_jogador, -90)   
    if teclas[K_w]:  
        y -= velocidade 
        img_rotacionada = pygame.transform.rotate(img_jogador, 0)   
    if teclas[K_s]:
        y += velocidade
        img_rotacionada = pygame.transform.rotate(img_jogador, 180)   

    if x < 0: 
        x = 0
    if x > largura - bloco_largura: 
        x = largura - bloco_largura
    if y < 0:
        y = 0
    if y > altura - bloco_altura:
        y = altura - bloco_altura
    
    jogador = pygame.Rect(x, y, bloco_largura, bloco_altura)
    if jogador.colliderect(alvo):
        contador = contador + 1
        alvo.x = randint(0,largura - 30)
        alvo.y = randint(0,altura - 30)

    relogio.tick(100)
    tela.blit(img_fundo, (0,0))
    texto = fonte.render(str(contador), True, (255,255,255))
    tela.blit(texto, (600,1))
    tela.blit(img_rotacionada, (x, y))
    tela.blit(img_alvo, (alvo.x , alvo.y))
    
    pygame.display.update()
