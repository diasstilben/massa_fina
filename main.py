import pygame 
from pygame.locals import *
from sys import exit #Função para fechar a janela 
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

tela = pygame.display.set_mode((largura,altura))

pygame.display.set_caption('Jogo')

relogio = pygame.time.Clock()

while True: #Loop principal do jogo

    relogio.tick(100)
    tela.fill((0,0,0))
    for event in pygame.event.get():
        if event.type == QUIT:
            pygame.quit()
            exit()
    
    teclas = pygame.key.get_pressed()
    if teclas[K_a]:
        x -= velocidade 
    if teclas[K_d]:
        x += velocidade
    if teclas[K_w]:  
        y -= velocidade 
    if teclas[K_s]:
        y += velocidade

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

    texto = fonte.render(str(contador), True, (255,255,255))
    tela.blit(texto, (600,1))
    pygame.draw.rect(tela,(255,0,0), (x,y,bloco_largura,bloco_altura)) #Desenhar o quadrado
    pygame.draw.rect(tela,(0,255,0),alvo)

    pygame.display.update()
